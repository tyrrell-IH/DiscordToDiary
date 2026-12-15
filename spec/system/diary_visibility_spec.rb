require "rails_helper"

RSpec.describe "Diary visibility", type: :system do
  let!(:diary_owner) { FactoryBot.create(:user) }

  let!(:diary) do
    FactoryBot.create(
      :diary,
      user: diary_owner,
      visibility: :everyone
    )
  end

  context "when the viewer is the owner" do
    before do
      OmniAuth.config.test_mode = true
      log_in_as(diary_owner)
    end

    after do
      OmniAuth.config.test_mode = false
      OmniAuth.config.mock_auth[:discord] = nil
    end

    it "changes the visibility without leaving the diary page" do
      visit diary_path(diary)

      within("turbo-frame#visibility_diary_#{diary.id}") do
        expect(page).to have_css(
                          'button[aria-pressed="true"]',
                          text: "公開",
                          exact_text: true
                        )

        click_button "非公開", exact: true

        expect(page).to have_css(
                          'button[aria-pressed="true"]',
                          text: "非公開",
                          exact_text: true
                        )
        expect(page).to have_css(
                          'button[aria-pressed="false"]',
                          text: "公開",
                          exact_text: true
                        )
      end

      expect(page).to have_current_path(diary_path(diary))

      page.refresh

      within("turbo-frame#visibility_diary_#{diary.id}") do
        expect(page).to have_css(
                          'button[aria-pressed="true"]',
                          text: "非公開",
                          exact_text: true
                        )
      end
    end
  end
end
