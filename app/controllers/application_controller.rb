class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  around_action :use_locale
  before_action :load_account
  helper_method :current_account, :admin?, :owner?

  private

  def use_locale(&action)
    preferred = cookies[:locale].presence_in(I18n.available_locales.map(&:to_s))
    I18n.with_locale(preferred || I18n.default_locale, &action)
  end

  def load_account
    return head :forbidden unless request.local?
    response.headers["Cache-Control"] = "no-store"
    account = Account.find(session[:login])
    if account && !account["blocked"] && account["revision"] == session[:revision]
      Account::Current.account = account
    end
  end

  def current_account = Account::Current.account
  def admin? = current_account&.dig("role") == "admin"
  def owner? = current_account&.dig("owner")

  def require_login
    return if current_account
    session[:return_path] = request.path if request.get? && request.format.html?
    redirect_to login_path
  end

  def require_admin
    head :forbidden unless admin?
  end
end
