# Local AI Usage Guide

This guide helps you utilize the local AI models (`llama3.1` and `sqlcoder:7b`) effectively for financial planning and analysis.

## Model Selection Guide

### 🧠 **Llama 3.1 (8B)**
**Best for:** Reasoning, analysis, planning, suggestions, and summarizing text.
**When to use:**
- You want advice or recommendations.
- You need to understand financial concepts.
- You want to analyze risks or opportunities based on text.

### 💾 **SQLCoder (7B)**
**Best for:** Querying your data, calculating totals, finding specific transactions.
**When to use:**
- You have a specific question about your numbers.
- You want to know "how much", "when", or "what".
- You need a list of transactions matching criteria.

---

## Example Questions & Requests

### 📊 Data Queries (Use `sqlcoder:7b`)

**Spending & Budgeting**
- "How much did I spend on 'Groceries' last month?"
- "What was my total spending in 2024?"
- "List all transactions greater than $500 from the last 3 months."
- "Show me my top 5 most expensive transactions."
- "What is the total value of my 'Tech' investments?"

**Income & Cash Flow**
- "How much income did I receive in October?"
- "What is my average monthly spending on 'Utilities'?"
- "Show me all deposits from 'Employer Inc'."

**Assets & Liabilities**
- "What is the current balance of my 'Savings' account?"
- "List all liabilities with an interest rate above 5%."

### 💡 Planning & Analysis (Use `llama3.1`)

**Financial Planning**
- "Create a monthly budget plan for a $5000 income with a goal to save 20%."
- "Suggest ways to reduce spending on dining out."
- "What are good strategies for paying off high-interest debt?"
- "Explain the 50/30/20 budgeting rule."

**Investment Analysis**
- "Analyze the risks of investing heavily in a single sector."
- "What is the difference between an ETF and a Mutual Fund?"
- "Suggest a diversified portfolio allocation for a moderate risk tolerance."

**Insights**
- "Review my recent spending habits (paste summary) and suggest improvements."
- "What are the tax implications of selling stocks short-term vs long-term?"

---

## Pro Tips
1. **Be Specific:** For SQLCoder, specify dates (e.g., "last month", "2024") and categories clearly.
2. **Context Matters:** Llama 3.1 doesn't know your database directly unless you feed it data. Use SQLCoder to get the numbers, then ask Llama 3.1 to analyze them.
3. **Verify:** Always double-check AI-generated numbers against your actual dashboard.
