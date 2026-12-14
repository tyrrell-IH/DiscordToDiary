require "rails_helper"

RSpec.describe "User selection", type: :system do
  let!(:diary_owner) { FactoryBot.create(:user) }

  let!(:diary) do
    FactoryBot.create(
      :diary,
      user: diary_owner,
      visibility: visibility,
      date: Date.new(2026, 1, 1)
    )
  end

  context "when the viewer is not logged in" do
    let(:visibility) { :everyone }

    it "opens the selected user's public diary list" do
      visit login_path

      find("button.site-header-menu-button").click

      within("turbo-frame#user-selection") do
        select "#{diary_owner.display_name} (@#{diary_owner.discord_user_name})",
               from: "ユーザーの日記を見る"
        click_button "表示"
      end

      expect(page).to have_current_path(user_diaries_path(diary_owner))

      within(".diary-list") do
        expect(page).to have_css(
                          ".diary-owner-name",
                          text: diary_owner.display_name
                        )
        expect(page).to have_link(href: diary_path(diary))
      end
    end
  end

  context "when the viewer is logged in" do
    let(:visibility) { :members_only }
    let(:viewer) { FactoryBot.create(:user) }

    before do
      OmniAuth.config.test_mode = true
      log_in_as(viewer)
    end

    after do
      OmniAuth.config.test_mode = false
      OmniAuth.config.mock_auth[:discord] = nil
    end

    it "opens the selected user's members-only diary list" do
      find("button.site-header-menu-button").click

      find("#header-menu-panel").scroll_to(:bottom)

      within("turbo-frame#user-selection") do
        select "#{diary_owner.display_name} (@#{diary_owner.discord_user_name})",
               from: "ユーザーの日記を見る"
        click_button "表示"
      end

      expect(page).to have_current_path(user_diaries_path(diary_owner))

      within(".diary-list") do
        expect(page).to have_css(
                          ".diary-owner-name",
                          text: diary_owner.display_name
                        )
        expect(page).to have_link(href: diary_path(diary))
      end
    end
  end
end
