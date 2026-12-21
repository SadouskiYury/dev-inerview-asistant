class SessionsController < ApplicationController
  def new
    @setup = StudyStore.list("account/").empty?
  end

  def setup
    return head :forbidden if StudyStore.list("account/").any?
    @setup = true
    sign_in Account.create(params[:login], params[:password], owner: true)
  end

  def create
    sign_in Account.authenticate(params[:login], params[:password])
  end

  def destroy
    reset_session
    redirect_to root_path, status: :see_other
  end

  private

  def sign_in(account)
    unless account
      flash.now[:alert] = "Check your username and password."
      return render :new, status: 422
    end
    destination = session[:return_path]
    reset_session
    session[:login] = account["login"]
    session[:revision] = account["revision"]
    redirect_to destination || (admin_role?(account) ? admin_path : study_path)
  end

  def admin_role?(account)
    account["role"] == "admin"
  end
end
