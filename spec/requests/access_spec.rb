require "rails_helper"

RSpec.describe "Local accounts", type: :request, anonymous: true do
  let(:credentials) { { login: "owner", password: "example local passphrase" } }

  it "reserves existing private records for the first admin and isolates learners" do
    StudyStore.put("personal", { "b-1" => "Private original?\nPrivate example" })
    get "/study/cards/b-1"
    expect(response).to redirect_to(login_path)
    post "/setup", params: credentials
    get "/behavioral"
    expect(response.body).to include("Private original?")
    post "/setup", params: credentials.merge(login: "second")
    expect(response.status).to eq(403)
    post "/admin/users", params: credentials.merge(login: "learner")
    delete "/logout"
    post "/login", params: credentials.merge(login: "learner")
    get "/study/cards/b-1"
    expect(response.body).not_to include("Private example")
    post "/study/cards/b-1", params: { answer: "Learner notes" }
    get "/admin"
    expect(response.status).to eq(403)
    post "/study/import"
    expect(response.status).to eq(403)
    delete "/logout"
    post "/login", params: credentials
    get "/study/cards/b-1"
    expect(response.body).to include("Private example")
    expect(response.body).not_to include("Learner notes")
  end

  it "denies invalid credentials and rejects self-blocking" do
    post "/setup", params: credentials
    patch "/admin/users/owner", params: { blocked: "1" }
    expect(response.status).to eq(403)
    delete "/logout"
    post "/login", params: credentials.merge(password: "wrong")
    expect(response.status).to eq(422)
    get "/admin"
    expect(response).to redirect_to(login_path)
  end

  it "revokes active sessions on promotion and blocking without transferring owner data" do
    post "/setup", params: credentials
    learner = credentials.merge(login: "candidate")
    post "/admin/users", params: learner
    other = open_session
    other.post "/login", params: learner
    other.get "/study"
    expect(other.response.status).to eq(200)
    patch "/admin/users/candidate", params: { role: "admin" }
    other.get "/admin"
    expect(other.response.status).to eq(302)
    other.post "/login", params: learner
    other.get "/admin"
    expect(other.response.status).to eq(200)
    patch "/admin/users/candidate", params: { role: "learner", blocked: "1" }
    other.get "/study"
    expect(other.response.status).to eq(302)
    other.post "/login", params: learner
    expect(other.response.status).to eq(422)
  end
end
