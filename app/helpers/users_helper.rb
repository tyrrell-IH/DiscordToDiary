module UsersHelper
  def user_selection_label(user)
    "#{user.display_name} (@#{user.discord_user_name})"
  end
end
