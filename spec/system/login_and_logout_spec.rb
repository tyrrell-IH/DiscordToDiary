require 'rails_helper'

RSpec.describe "Login and logout", type: :system do
  let(:auth_info) do
    OmniAuth::AuthHash.new(
      provider: "discord",
      uid: "12345",
      info: {
        name: "user_name",
        image: "https://example.com/image.png"
      },
      extra: {
        raw_info: {
          global_name: "global_name"
        }
      }
    )
  end

  before do
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:discord] = auth_info
  end

  after do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:discord] = nil
  end

  it "logs the user in and logs them out" do
    visit login_path
    click_button "Discordでログイン"

    expect(page).to have_content("ログインしました")

    user = User.find_by!(discord_user_id: auth_info.uid)
    expect(page).to have_current_path(user_diaries_path(user))

    find("button.site-header-menu-button").click

    within("#header-menu-panel") do
      click_button "ログアウト"
    end

    expect(page).to have_current_path(login_path)
    expect(page).to have_content("ログアウトしました")
    expect(page).to have_button("Discordでログイン")
  end
end
