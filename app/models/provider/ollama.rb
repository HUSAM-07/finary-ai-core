class Provider::Ollama < Provider
  include LlmConcept

  Error = Class.new(Provider::Error)

  MODELS = %w[llama3.1 sqlcoder:7b]

  def initialize(access_token = nil)
    # Access token is not needed for local Ollama, but keeping signature consistent
    @client = ::Ollama.new(
      credentials: { address: "http://localhost:11434" },
      options: { server_sent_events: true }
    )
  end

  def supports_model?(model)
    MODELS.include?(model)
  end

  def chat_response(prompt, model:, instructions: nil, functions: [], function_results: [], streamer: nil, previous_response_id: nil)
    Rails.logger.info "Provider::Ollama#chat_response called with model: #{model}, prompt: #{prompt}"
    with_provider_response do
      messages = []

      if instructions.present?
        messages << { role: "system", content: instructions }
      end

      # TODO: Handle history/context if needed, for now just current prompt
      # In a real implementation, we'd reconstruct the conversation from previous_response_id or passed messages
      # But LlmConcept seems to pass just 'prompt' (latest user message content)

      messages << { role: "user", content: prompt }

      # Stream proxy
      stream_proxy = if streamer.present?
        proc do |chunk|
          # Ollama chunk format: {"model"=>"llama3.1", "created_at"=>"...", "message"=>{"role"=>"assistant", "content"=>"Hello"}, "done"=>false}
          # or for generate: {"response"=>"..."}

          # We need to adapt this to ChatStreamChunk
          # ChatStreamChunk = Data.define(:type, :data)
          # type: "output_text" or "response"

          if chunk["message"].present?
            content = chunk["message"]["content"]
            if content.present?
              streamer.call(ChatStreamChunk.new(type: "output_text", data: content))
            end
          end

          if chunk["done"]
            # Final chunk might contain stats, but we need to emit a "response" type chunk with ID?
            # OpenAI provider emits "response" chunk with ID.
            # We'll generate a dummy ID or use one if provided.
            streamer.call(ChatStreamChunk.new(type: "response", data: ChatResponse.new(id: "ollama-#{SecureRandom.hex(4)}", model: model, messages: [], function_requests: [])))
          end
        end
      else
        nil
      end

      response = client.chat(
        {
          model: model,
          messages: messages,
          stream: stream_proxy.present?
        },
        &stream_proxy
      )

      if stream_proxy.present?
        # If streaming, the proxy handles everything. We might need to return the final response object if the caller expects it.
        # Provider::Openai returns the response chunk data.
        # For now, let's assume the streamer handling is sufficient or we return a final struct.
        ChatResponse.new(id: "ollama-stream-done", model: model, messages: [], function_requests: [])
      else
        # Non-streaming response
        # Ollama response might be an Array of chunks or a single Hash
        if response.is_a?(Array)
          content = response.map { |chunk| chunk.dig("message", "content") }.join
        else
          content = response.dig("message", "content")
        end

        ChatResponse.new(
          id: "ollama-#{SecureRandom.hex(4)}",
          model: model,
          messages: [ ChatMessage.new(id: "msg-#{SecureRandom.hex(4)}", output_text: content) ],
          function_requests: []
        )
      end
    end
  end

  private
    attr_reader :client
end
