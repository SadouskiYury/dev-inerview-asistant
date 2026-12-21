require "rails_helper"

RSpec.describe "Personal study", type: :request do
  it "keeps the catalog and private features separate" do
    get "/study"
    expect(response).to have_http_status(:ok)
    expect(PracticeCatalog.cards.keys.grep(/^b-/).size).to eq(23)
    expect(PracticeCatalog.cards.keys.grep(/^r-/).size).to eq(7)
    PracticeCatalog.cards.each_key do |key|
      get "/study/cards/#{key}"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("data-controller=\"interview\"")
    end
    post "/study/live", params: { id: "b-20", reply: "hi" }
    expect(response).to have_http_status(:forbidden)
  end

  it "rejects unknown tasks and invalid imports" do
    get "/study/cards/missing"
    expect(response).to have_http_status(:not_found)
    post "/study/import"
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "stores a private answer and rubric without affecting the course score" do
    post "/study/cards/b-5", params: { answer: "My own example", marks: ["0"] }
    expect(response).to be_redirect
    get "/study/cards/b-5"
    expect(response.body).to include("My own example")
    expect(Attempt.all.size).to eq(0)
  end
end
