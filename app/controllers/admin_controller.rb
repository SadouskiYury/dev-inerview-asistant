class AdminController < ApplicationController
  before_action :require_login
  before_action :require_admin

  def index
    @users = StudyStore.list("account/")
  end

  def create
    account = Account.create(params[:login], params[:password])
    redirect_to admin_path, notice: account ? "Learner created." : "Check the username and password. Usernames must be unique."
  end

  def update
    account = Account.find(params[:login])
    return head :not_found unless account
    return head :forbidden if account["owner"] || account["login"] == current_account["login"]
    return head :forbidden unless owner? || (account["role"] == "learner" && params[:role] == "learner")
    return head :bad_request unless %w[admin learner].include?(params[:role])
    account.merge!("role" => params[:role], "blocked" => params[:blocked] == "1", "revision" => SecureRandom.uuid)
    StudyStore.put("account/#{account.fetch('login')}", account)
    redirect_to admin_path, notice: "Account updated. Previous sessions revoked."
  end
end
