class LocalesController < ApplicationController
  def update
    locale = params[:locale].presence_in(I18n.available_locales.map(&:to_s))
    return head :bad_request unless locale

    cookies[:locale] = { value: locale, expires: 1.year.from_now, same_site: :lax }
    redirect_back_or_to root_path, allow_other_host: false, status: :see_other
  end
end
