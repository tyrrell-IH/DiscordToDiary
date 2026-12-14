class UsersController < ApplicationController
  ALLOWED_DEFAULT_VISIBILITIES = %w[everyone members_only only_me].freeze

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

  def update
    raise ActiveRecord::RecordNotFound unless current_user

    attributes = user_params

    unless ALLOWED_DEFAULT_VISIBILITIES.include?(attributes[:default_visibility])
      render partial: "users/default_visibility_form",
             formats: [ :html ],
             locals: { error: "公開範囲の指定が不正です。" },
             status: :unprocessable_content
      return
    end

    if current_user.update(attributes)
      render partial: "users/default_visibility_form",
             formats: [ :html ],
             locals: { saved: true }
    else
      current_user.reload

      render partial: "users/default_visibility_form",
             formats: [ :html ],
             locals: {
               error: "保存できませんでした。もう一度選択してください。"
             },
             status: :unprocessable_content
    end
  end

  private

  def user_params
    params.require(:user).permit(:default_visibility)
  end
end
