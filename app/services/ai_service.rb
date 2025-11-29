require "ollama-ai"

class AiService
  def initialize
    @client = Ollama.new(
      credentials: { address: "http://localhost:11434" },
      options: { server_sent_events: true }
    )
  end

  # Scenario A: Analyze Financial Text (News, Reports)
  # Uses Llama 3.1 for its superior reasoning
  def analyze_financial_text(text)
    prompt = <<~PROMPT
      You are a senior financial analyst. Be concise.
      Analyze the risks in this statement: #{text}
    PROMPT

    response = @client.generate(
      {
        model: "llama3.1",
        prompt: prompt,
        stream: false
      }
    )

    handle_response(response)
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

    response = @client.generate(
      {
        model: "sqlcoder:7b",
        prompt: prompt,
        stream: false,
        options: {
          temperature: 0.0 # Zero temperature for deterministic code
        }
      }
    )

    clean_sql(handle_response(response))
  end

  private

    def handle_response(response)
      if response.is_a?(Array)
        response.map { |r| r["response"] }.join
      elsif response.is_a?(Hash)
        response["response"]
      else
        response.to_s
      end
    end

    def clean_sql(text)
      # Remove markdown code blocks if the model adds them
      text.gsub(/```sql|```/, "").gsub(/<s>|<\/s>/, "").strip
    end
end
