require "rails_helper"

RSpec.describe "Default visibility", type: :system do
  let!(:user) do
    FactoryBot.create(:user, default_visibility: :members_only)
  end

  before do
    OmniAuth.config.test_mode = true
    log_in_as(user)
  end

  after do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:discord] = nil
  end

  it "shows the saved default visibility" do
    find("button.site-header-menu-button").click

    within("turbo-frame#default-visibility") do
      expect(page).to have_checked_field("登録ユーザー限定")
      expect(page).to have_unchecked_field("公開", exact: true)
      expect(page).to have_unchecked_field("非公開", exact: true)
    end
  end

  it "saves the default visibility and closes the menu without leaving the page" do
    original_path = page.current_path

    find("button.site-header-menu-button").click

    within("turbo-frame#default-visibility") do
      choose "非公開", exact: true
      click_button "保存"
    end

    expect(page).not_to have_css("#header-menu-panel")
    expect(page).to have_current_path(original_path)

    find("button.site-header-menu-button").click

    within("turbo-frame#default-visibility") do
      expect(page).to have_checked_field("非公開", exact: true)
    end

    # 再読み込みしたとき、チェックが保存した値に変更されていることの確認
    page.refresh

    find("button.site-header-menu-button").click

    within("turbo-frame#default-visibility") do
      expect(page).to have_checked_field("非公開", exact: true)
    end
  end

  it "restores the saved selection when reopened without saving" do
    find("button.site-header-menu-button").click

    within("turbo-frame#default-visibility") do
      choose "非公開", exact: true

      expect(page).to have_checked_field("非公開", exact: true)
    end

    find("button.site-header-menu-button").click
    expect(page).not_to have_css("#header-menu-panel")

    find("button.site-header-menu-button").click

    within("turbo-frame#default-visibility") do
      expect(page).to have_checked_field("登録ユーザー限定")
      expect(page).to have_unchecked_field("非公開", exact: true)
    end
  end
end
