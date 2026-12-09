class UsersController < ApplicationController
  def index
    visible_diaries =
      if current_user
        Diary.where(visibility: [ :everyone, :members_only ])
             .or(Diary.where(user_id: current_user.id))
      else
        Diary.where(visibility: :everyone)
      end

    @users = User.where(id: visible_diaries.select(:user_id))
                 .order(:id)

    if params[:user_id].present?
      user = @users.find(params[:user_id])

      redirect_to user_diaries_path(user)
    end
  end
end
