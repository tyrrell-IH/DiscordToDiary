module ApplicationHelper
  def visibility_options
    [
      [ "公開", "everyone" ],
      [ "登録ユーザー限定", "members_only" ],
      [ "非公開", "only_me" ]
    ]
  end
end
