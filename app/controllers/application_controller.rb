class ApplicationController < ActionController::API
  include Authenticable
  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError, with: :render_forbidden
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def render_forbidden
    render json: { errors: ['You are not authorized to perform this action'] }, status: :forbidden
  end

  def render_not_found
    render json: { errors: ['Resource not found'] }, status: :not_found
  end
end
