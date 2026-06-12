# build_vectorizer.py
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
import pickle

# 1. Load spam.csv
data = pd.read_csv('spam.csv', encoding='latin-1')

# 2. Clean the data
data = data[['v1', 'v2']]
data.columns = ['label', 'text']

# 3. Create and fit the vectorizer
vectorizer = TfidfVectorizer()
vectorizer.fit(data['text'])

# 4. Save the vectorizer
with open('vectorizer.pkl', 'wb') as f:
    pickle.dump(vectorizer, f)

print("✅ New vectorizer.pkl built successfully!")
