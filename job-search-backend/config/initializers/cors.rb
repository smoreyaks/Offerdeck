# Be sure to restart your server when you modify this file.
#
# Only the Angular app may call this API cross-origin (Login plan: locked
# allowed origins). credentials: true lets the browser send the session cookie;
# with credentials the origin must be exact, never "*". Set ANGULAR_ORIGIN to
# the deployed Angular address in production.

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV.fetch("ANGULAR_ORIGIN", "http://localhost:4200")

    resource "*",
             headers: :any,
             methods: %i[get post patch put delete options head],
             credentials: true
  end
end
