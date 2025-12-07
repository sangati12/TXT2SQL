import chromadb
from langchain.text_splitter import RecursiveCharacterTextSplitter
from langchain_community.vectorstores import Chroma
from langchain.schema import Document
from chromadb.utils import embedding_functions
import json
from langchain_core.embeddings import Embeddings
from chromadb.api.types import EmbeddingFunction
from langchain.vectorstores.chroma import Chroma
from chromadb.utils.embedding_functions import SentenceTransformerEmbeddingFunction

class ChromaEmbeddingsAdapter(Embeddings):
    def __init__(self, embedding_function: EmbeddingFunction):
        self.embedding_function = embedding_function

    def embed_documents(self, texts):
        return self.embedding_function([text.split('\nSQL: ')[0].replace('QUESTION: ', '') for text in texts])

    def embed_query(self, query):
        return self.embedding_function([query])[0]

SQL_FILE_PATH = "./chatbot.sql"
CHROMA_DB_PATH = "chroma_sql_db"
TRAINDATA_FILE_PATH = "./traindata_json.json"

# Load SQL File
def read_file(file_path: str) -> str:
    with open(file_path, "r", encoding="utf-8") as f:
        return f.read()

# Load JSON Training Data
def read_json_file(file_path: str) -> list:
    with open(file_path, "r", encoding="utf-8") as f:
        return json.load(f)  # Load as list of dicts

# Function to split text into chunks
def split_text_into_chunks(text: str, chunk_size: int = 512, chunk_overlap: int = 100, separators: list = None) -> list:
    text_splitter = RecursiveCharacterTextSplitter(
        chunk_size=chunk_size,
        chunk_overlap=chunk_overlap,
        separators=separators
    )
    return text_splitter.split_text(text)

# Load and Split SQL Schema
sql_text = read_file(SQL_FILE_PATH)
sql_chunks = split_text_into_chunks(
    sql_text,
    chunk_size=512,
    chunk_overlap=50,
    separators=["DROP TABLE IF EXISTS"]
)

sql_documents = [Document(page_content=chunk) for chunk in sql_chunks]

# Initialize embedding function
embeddings = ChromaEmbeddingsAdapter(SentenceTransformerEmbeddingFunction(model_name="all-MiniLM-L6-v2"))

# Store SQL schema in ChromaDB
chroma_db = Chroma.from_documents(
    sql_documents, 
    persist_directory=CHROMA_DB_PATH,
    embedding=embeddings
)
print(f"✅ Stored {len(sql_documents)} SQL schema chunks in ChromaDB.")

# Load and Structure Training Data
traindata = read_json_file(TRAINDATA_FILE_PATH)

# Ensure each chunk contains only one question in embedding and question-SQL pair in metadata
traindata_chunks = [
    Document(
        page_content=entry['QUESTION'],
        metadata={"QUESTION": entry['QUESTION'], "SQL": entry['SQL'], "SCHEMA": entry['SCHEMA']}
    )
    for entry in traindata if 'QUESTION' in entry and 'SQL' in entry and 'SCHEMA' in entry
]

# Store Training Data in ChromaDB
chroma_db = Chroma.from_documents(
    traindata_chunks, 
    persist_directory=CHROMA_DB_PATH,
    embedding=embeddings
)

print(f"✅ Stored {len(traindata_chunks)} training data chunks in ChromaDB.")
