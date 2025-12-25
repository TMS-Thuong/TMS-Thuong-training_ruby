class AuthenticationController < ApplicationController
  skip_before_action :authenticate_user!, only: [:login, :refresh, :logout]

  def login
    result = AuthenticationService.login(
      email: login_params[:email],
      password: login_params[:password]
    )

    if result[:success]
      render json: AuthenticationSerializer.serialize_login(result), status: :ok
    else
      render json: AuthenticationSerializer.serialize_login(result), status: :unauthorized
    end
  rescue ActionController::ParameterMissing => e
    render json: AuthenticationResponseSerializer.serialize_error(
      errors: [e.message],
      status: '400'
    ), status: :bad_request
  end

  def logout
    result = AuthenticationService.logout(refresh_token: logout_params[:refresh_token])

    if result[:success]
      render json: AuthenticationSerializer.serialize_logout(result), status: :ok
    else
      render json: AuthenticationSerializer.serialize_logout(result), status: :unprocessable_content
    end
  end

  def refresh
    result = AuthenticationService.refresh(refresh_token: refresh_params[:refresh_token])

    if result[:success]
      render json: AuthenticationSerializer.serialize_refresh(result), status: :ok
    else
      render json: AuthenticationSerializer.serialize_refresh(result), status: :unauthorized
    end
  rescue ActionController::ParameterMissing => e
    render json: AuthenticationResponseSerializer.serialize_error(
      errors: [e.message],
      status: '400'
    ), status: :bad_request
  end

  private

  def login_params
    params.require(:authentication).permit(:email, :password)
  end

  def logout_params
    params.require(:authentication).permit(:refresh_token)
  end

  def refresh_params
    params.require(:authentication).permit(:refresh_token)
  end
end

