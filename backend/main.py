import datetime
import decimal
from langchain_community.llms.llamacpp import LlamaCpp
from langchain_core.callbacks import CallbackManager, StreamingStdOutCallbackHandler
from langchain_core.prompts import PromptTemplate
from langchain_core.output_parsers import StrOutputParser
from typing import Any
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from langchain.vectorstores import Chroma
from chromadb.utils.embedding_functions.sentence_transformer_embedding_function import SentenceTransformerEmbeddingFunction
from langchain_core.embeddings import Embeddings
from chromadb.api.types import EmbeddingFunction
import mysql.connector
import json
import re  
from fastapi.middleware.cors import CORSMiddleware


app = FastAPI()

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password="",
    database='chatbot'
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],  
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class QueryRequest(BaseModel):
    user_query: str

class ChromaEmbeddingsAdapter(Embeddings):
    def __init__(self, ef: EmbeddingFunction):
        self.ef = ef

    def embed_documents(self, texts):
        return self.ef(texts)

    def embed_query(self, query):
        return self.ef([query])[0]

CHROMA_DB_PATH = "chroma_sql_db"
embeddings = ChromaEmbeddingsAdapter(SentenceTransformerEmbeddingFunction(model_name="all-MiniLM-L6-v2"))
db = Chroma(persist_directory=CHROMA_DB_PATH, embedding_function=embeddings)


callback_manager = CallbackManager([StreamingStdOutCallbackHandler()])

def retrieve_schema(question, k=1):
    """Retrieve the most relevant SQL schema chunks based on user question."""
    results = db.similarity_search(question, k=k)
    retrieved_chunks=[]
    #retrieved_chunks =[json.dumps(res.metadata) for res in results]
    for res in results:
        metadata = res.metadata if hasattr(res, 'metadata') else {}
        retrieved_chunks.append(json.dumps(metadata))
    retrieved_text = "\n\n".join(retrieved_chunks)
    is_rag_used = bool(retrieved_text)  
    print(f"RAG Used: {is_rag_used}")
    if is_rag_used:
         print("Retrieved Chunks:")
         for chunk in retrieved_chunks:
             print(chunk)
    return retrieved_text


def extract_sql(response):
    """
    Extracts the first valid SQL query from LLM response.
    """
    match = re.search(r'(SELECT.*?;)', response, re.DOTALL | re.IGNORECASE)
    return match.group() if match else None

def generate_sql_query(user_query, retries=2):
    """Retrieves schema and generates an SQL query using LLM."""
    schema_info = retrieve_schema(user_query)
    schema_info = json.loads(schema_info)

    
    EXAMPLE_QUESTION = schema_info['QUESTION']
    EXAMPLE_SQL = schema_info['SQL']
    EXAMPLE_SCHEMA = schema_info.get('SCHEMA',None)
    prompt_template = PromptTemplate(
            template="""
        You are a MySQL expert. Your task is to generate precise MySQL query based on the provided context and question.
        Map the entities to the given database schema.
        
        Context:
        QUESTION: {EXAMPLE_QUESTION}
        SQL: {EXAMPLE_SQL}

        MySQL Table Schema Details:
        
        {EXAMPLE_SCHEMA}

        Guidelines:
        - Produce exactly one SQL query.
        - Generate an accurate MySQL query based on the context.
        - Format your answer strictly as: SQL: <your_query>;
        - Do not include any explanations, commentary, or additional text.
        
        Question:
        {question}
        SQL:
        """,
            input_variables=["EXAMPLE_QUESTION", "EXAMPLE_SQL","EXAMPLE_SCHEMA","question"]
        )
    
    for _ in range(retries + 1):
        prompt = prompt_template.format(EXAMPLE_QUESTION=EXAMPLE_QUESTION,EXAMPLE_SQL=EXAMPLE_SQL, EXAMPLE_SCHEMA=EXAMPLE_SCHEMA, question=user_query)
        print(prompt)
        llm = LlamaCpp(
            model_path="./unsloth.Q8_0.gguf",
            max_tokens=512,
            top_p=1,
            callback_manager=callback_manager,
            n_ctx=2048,
            verbose=False,
        )
        response = llm._call(prompt)
        print("-*-*-*-*-*-*-*-*-*-*-*")
        print("Raw LLM response:", response)
        print("------------------------------")
        sql_query = extract_sql(response)
        if sql_query:
                return sql_query
        return None

    
def execute_and_format_sql(match):
    """
    Executes an SQL query, handles errors silently, and formats the result for LLM processing.

    Args:
        match (str): The SQL query to execute.

    Returns:
        A dictionary with formatted results or an error message.
    """
    try:
        cursor = connection.cursor()
        cursor.execute(match)
        result = cursor.fetchall()
        if not result:
            return {"message": "No data found for query"}

        
        if cursor.description:
            columns = [col[0] for col in cursor.description]
    
        formatted_data = []
        for row in result:
            row_dict = {}
            for i, value in enumerate(row):
                
                if isinstance(value, (datetime.date, datetime.datetime)):
                    row_dict[columns[i]] = value.isoformat()
                elif isinstance(value, decimal.Decimal):
                    row_dict[columns[i]] = float(value)
                else:
                    row_dict[columns[i]] = value
            formatted_data.append(row_dict)

        summary = {
            "row_count": len(formatted_data),
            "column_count": len(columns),
            "columns": columns
        }

        return {
            # "summary": summary,
            "data": formatted_data
        }

    except mysql.connector.Error as err:
        print(f"Silent Error Logged: {err}")  
        return {"error": "Unable to process your request."}
        
        
@app.post("/convert-to-sql")
async def convert_to_sql(request: QueryRequest) -> Any:
    try:
        # Generate and execute SQL query
        sql_query = generate_sql_query(request.user_query)
        if not sql_query:
            return {"error": "Failed to generate a valid SQL query."}
        
        query_result = execute_and_format_sql(sql_query)

        if query_result is None:  
            print("SQL execution failed, regenerating query...")
            sql_query = generate_sql_query(request.user_query)
            if sql_query:
                query_result = execute_and_format_sql(sql_query)
        
        if not query_result:
            return query_result if query_result else {"error": "Unexpected issue"}
      

        llm_prompt = f"""

        You are an assistant that summarizes database query results into clear and natural language answers. 
        Given an input with a user question and a raw database output, generate a short sentence that directly answers the question.

        Summarize this database query result for "{request.user_query}: {json.dumps(query_result, indent=2)}"
        Do not provide any external information.
        output:

        """
        
        print(llm_prompt)
        #print("-------------------------------------------")
        llm = LlamaCpp(
            model_path="./test_unsloth.Q8_0.gguf",
            max_tokens=512,          
            top_p=1,
            callback_manager=callback_manager,
            n_ctx=2048,
            verbose=False,
            
        )
        res = llm._call(llm_prompt)
        print(res)
        
        return res
        
    except mysql.connector.Error as err:
        raise HTTPException(status_code=500, detail=f"Database error: {err}")
    except ValueError as ve:
        raise HTTPException(status_code=500, detail=str(ve))

    
