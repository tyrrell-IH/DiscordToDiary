require 'rails_helper'

RSpec.describe "Diary entry delete", type: :system do
  let!(:diary_owner) { FactoryBot.create(:user) }

  let!(:diary) do
    FactoryBot.create(:diary,
                      user: diary_owner,
                      visibility: "everyone",
                      date: Date.new(2026, 1, 1))
  end

  let!(:entry) do
    FactoryBot.create(:diary_entry,
                      diary: diary,
                      content: "削除する投稿")
  end

  let(:server_id) { "11111" }
  let(:channel_id) { "22222" }

  before do
    OmniAuth.config.test_mode = true

    allow(Rails.application.credentials)
      .to receive(:fetch).with(:discord)
                         .and_return({
                                       server_id: server_id,
                                       channel_id: channel_id
                                     })
  end

  after do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:discord] = nil
  end

  context "when the viewer is the owner" do
    before do
      log_in_as(diary_owner)
    end

    context "when other entries remain in the diary" do
      let!(:another_entry) do
        FactoryBot.create(:diary_entry,
                          diary: diary,
                          content: "残す投稿")
      end

      it "deletes only the selected entry and shows the diary" do
        visit diary_path(diary)

        accept_confirm do
          within(".diary-detail-entry", text: "削除する投稿") do
            click_button "削除"
          end
        end

        expect(page).to have_content("投稿を削除しました")
        expect(page).to have_current_path(diary_path(diary))
        expect(page).not_to have_content("削除する投稿")
        expect(page).to have_content("残す投稿")
      end
    end

    context "when the entry is the last one in the diary" do
      it "deletes the diary and shows the diary list for the same month" do
        visit diary_path(diary)

        accept_confirm do
          click_button "削除"
        end

        expect(page).to have_current_path(
                          user_diaries_path(
                            diary_owner,
                            diary_month: diary.date.strftime("%Y-%m")
                          )
                        )
        expect(page).to have_content("投稿を削除しました")
        expect(page).to have_content("2026年1月分の日記")
        expect(page).to have_content("日記がありません。")
      end
    end

    context "when deletion is canceled" do
      it "keeps the entry and stays on the diary detail page" do
        visit diary_path(diary)

        dismiss_confirm do
          click_button "削除"
        end

        expect(page).to have_current_path(diary_path(diary))
        expect(page).to have_content("削除する投稿")
        expect(page).to have_button("削除")
        expect(page).not_to have_content("投稿を削除しました")
      end
    end
  end

  context "when the viewer is logged in as another user" do
    let(:viewer) { FactoryBot.create(:user) }

    before do
      log_in_as(viewer)
    end

    it "does not show a delete button" do
      visit diary_path(diary)

      expect(page).to have_content(entry.content)
      expect(page).not_to have_button("削除")
    end
  end

  context "when the viewer is not logged in" do
    it "does not show a delete button" do
      visit diary_path(diary)

      expect(page).to have_content(entry.content)
      expect(page).not_to have_button("削除")
    end
  end
end
