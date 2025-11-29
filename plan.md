Instead of relying on a single model, use two specialized 7B-class models locally. This gives you the best results for different parts of your app:

For General Analysis: Llama 3.1 8B

Why: It is currently the state-of-the-art for this size. It follows instructions extremely well and is robust for analyzing financial text (news, summaries, strategy).

For Database Querying (Text-to-SQL): sqlcoder:7b

Why: This model is fine-tuned specifically to write SQL. If you ask Llama 3 to write SQL, it might halluncinate tables; sqlcoder is far more accurate when provided with your schema.

Technical Guide: Setting up Local AI with Ruby

Step 1: Checking if Ollama is running
ollama pull llama3.1
ollama pull sqlcoder:7b
Verify: Ensure Ollama is running on http://localhost:11434.

Step 2: Ruby Gem Selection
While there is an ollama-ruby gem, the community standard is actually to use the ruby-openai gem.

Why: It is better maintained and fully compatible with Ollama (since Ollama mimics the OpenAI API). This allows you to easily switch to cloud models (like GPT-4) later if you need to scale without rewriting code.

Add this to your Gemfile:

Ruby

gem 'ruby-openai'
Run bundle install.

Step 3: Implementation Code
Here is a complete service object pattern for your Rails/Ruby app.

File: app/services/ai_service.rb

Ruby

require 'openai'

class AiService
  def initialize
    # Point the client to your local Ollama instance
    @client = OpenAI::Client.new(
      access_token: "ollama", # Required dummy token
      uri_base: "http://localhost:11434",
      log_errors: true
    )
  end

  # Scenario A: Analyze Financial Text (News, Reports)
  # Uses Llama 3.1 for its superior reasoning
  def analyze_financial_text(text)
    response = @client.chat(
      parameters: {
        model: "llama3.1",
        messages: [
          { role: "system", content: "You are a senior financial analyst. Be concise." },
          { role: "user", content: "Analyze the risks in this statement: #{text}" }
        ],
        temperature: 0.2
      }
    )
    response.dig("choices", 0, "message", "content")
  end

  # Scenario B: Text-to-SQL for Postgres
  # Uses sqlcoder:7b for accurate query generation
  def generate_sql(question)
    # You must provide the schema context so the model knows your tables
    schema_context = <<~SCHEMA
      CREATE TABLE transactions (
        id SERIAL PRIMARY KEY,
        amount DECIMAL(10, 2),
        category VARCHAR(50),
        created_at TIMESTAMP
      );
    SCHEMA

    prompt = <<~PROMPT
      ### Instructions:
      Your task is to convert a question into a SQL query, given a Postgres database schema.
      Adhere to these rules:
      - **Deliberately go through the question and database schema word by word** to appropriately answer the question
      - **Use Table Aliases** to prevent ambiguity.
      - Return ONLY the SQL, no markdown or explanation.

      ### Input:
      Generate a SQL query that answers the question: #{question}
      This query will run on a database whose schema is represented in this string:
      #{schema_context}

      ### Response:
    PROMPT

    response = @client.chat(
      parameters: {
        model: "sqlcoder:7b",
        messages: [{ role: "user", content: prompt }],
        temperature: 0.0 # Zero temperature for deterministic code
      }
    )
    
    clean_sql(response.dig("choices", 0, "message", "content"))
  end

  private

  def clean_sql(text)
    # Remove markdown code blocks if the model adds them
    text.gsub(/```sql|```/, '').strip
  end
end
Step 4: Using it with Postgres
Critical Security Warning: Never run AI-generated SQL directly against your production database without limits.

Create a Read-Only User: Create a Postgres user that only has SELECT permissions.

Sanitization: Ensure the AI doesn't generate DROP, DELETE, or UPDATE commands (though the read-only user prevents this, regex validation is a good second layer).

Ruby

# Example usage in a controller or background job
ai = AiService.new

# 1. User asks a question
user_question = "What was our total revenue in transaction category 'Software' last month?"

# 2. Generate SQL
generated_sql = ai.generate_sql(user_question)
# => "SELECT SUM(amount) FROM transactions WHERE category = 'Software' AND created_at >= NOW() - INTERVAL '1 month';"

# 3. Execute safely (using a read-only connection if possible)
# Note: Always validate generated_sql before execution in real apps
results = ActiveRecord::Base.connection.execute(generated_sql)

# 4. (Optional) Feed results back to Llama 3 for a summary
summary = ai.analyze_financial_text("The data shows: #{results.to_a}. Summarize this for a dashboard.")
Summary of Strategy
Infrastructure: Run Ollama locally (or in a Docker container alongside your app).

Gem: ruby-openai configured for localhost:11434.

Models:

llama3.1 (8B) for chatting/reasoning.

sqlcoder:7b for turning questions into Postgres queries.