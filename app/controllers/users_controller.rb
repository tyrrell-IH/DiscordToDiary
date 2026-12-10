class UsersController < ApplicationController
  def index
    @users =
      if current_user
        User.with_diaries_visible_to(current_user)
      else
        User.with_public_diaries
      end

    @users = @users.order(:id)

    if params[:user_id].present?
      user = @users.find(params[:user_id])

      redirect_to user_diaries_path(user)
    end
  end
end
