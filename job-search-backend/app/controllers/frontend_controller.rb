# Hands out the built Angular app (PRD: merge the two Render services so the
# login cookie works). In production the Dockerfile compiles Angular into
# public/, where Rails serves its files, and moves index.html to
# frontend/index.html so it isn't served from public/ with the year-long cache.
# Every browser page load (see config/routes.rb) gets that page, so the app and
# the API share one address and the session cookie is first-party.
#
# Not part of the hexagonal core: this only serves a file, so it skips the
# Authentication concern. The Angular app checks the session itself.
class FrontendController < ActionController::API
  def show
    index = Rails.configuration.x.frontend_index
    return head :not_found unless File.file?(index)

    # Revalidate on every load, so a deploy's new script names are picked up.
    response.headers["Cache-Control"] = "no-cache"
    send_file index, type: "text/html", disposition: "inline"
  end
end
