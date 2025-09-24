require "bundler/setup"
Bundler.require

require "sinatra/reloader" if development?
require "dotenv/load"
require "openai"
require "./models"

# OpenAI APIクライアントのセットアップ
OpenAI.configure do |config|
  config.access_token = ENV.fetch("OPENAI_API_KEY")
end

# トップページ: 質問入力フォーム
get "/" do
  erb :index
end

# 質問を処理し、DBに保存
post "/create" do
  # ユーザーからの入力を受け取る
  prompt = params[:prompt]

  # OpenAI APIを呼び出して解答を生成
  client = OpenAI::Client.new
  chat_response = client.chat(
    parameters: {
      model: "gpt-3.5-turbo",
      messages: [{ role: "user", content: prompt }],
    },
  )
  response_text = chat_response.dig("choices", 0, "message", "content")

  # DBに保存
  Conversation.create(prompt: prompt, response: response_text)

  # 会話一覧ページにリダイレクト
  redirect "/conversations"
end

# 会話一覧ページ
get "/conversations" do
  @conversations = Conversation.order(id: :desc)
  erb :conversations
end

# 音声生成API
post "/speak/:id" do
  content_type :json

  # DBから対象の会話を取得
  conversation = Conversation.find(params[:id])
  text_to_speak = conversation.response

  # OpenAI APIを呼び出して音声を生成
  client = OpenAI::Client.new
  speech_response = client.audio.speech(
    parameters: {
      model: "tts-1",
      input: text_to_speak,
      voice: "alloy",
    },
  )

  # 音声データをBase64にエンコードして返す
  encoded_audio = Base64.strict_encode64(speech_response)
  { audio_content: "data:audio/mpeg;base64,#{encoded_audio}" }.to_json
end