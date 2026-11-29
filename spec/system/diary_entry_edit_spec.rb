require 'rails_helper'

RSpec.describe "Diary entry edit", type: :system do
  let!(:diary_owner) { FactoryBot.create(:user) }
  let!(:diary) { FactoryBot.create(:diary,
                                   user: diary_owner,
                                   visibility: "everyone",
                                   date: Date.new(2026, 1, 1)) }
  let!(:entry) { FactoryBot.create(:diary_entry,
                                   diary: diary,
                                   content: "編集前の本文") }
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

    log_in_as(diary_owner)
  end

  after do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:discord] = nil
  end

  it "opens the entry edit page when the edit link is clicked" do
    visit diary_path(diary)

    click_link "編集"

    expect(page).to have_current_path(edit_diary_entry_path(entry))
    expect(page).to have_css("h1.diary-entry-edit-title", text: "投稿を編集")
  end

  it "updates the content and shows the diary" do
    visit edit_diary_entry_path(entry)

    fill_in "本文", with: "散歩しました"
    click_button "変更した内容で保存"

    expect(page).to have_current_path(diary_path(diary))
    expect(page).to have_content("散歩しました")
    expect(page).not_to have_content("編集前の本文")
    expect(page).to have_content("投稿を更新しました")
  end

  context "when the entry has attachments" do
    let!(:attachment_to_remove) do
      FactoryBot.create(:diary_attachment, :with_image,
                        diary_entry: entry,
                        position: 0,
                        image_filename: "remove.png")
    end

    let!(:attachment_to_keep) do
      FactoryBot.create(:diary_attachment, :with_image,
                        diary_entry: entry,
                        position: 1,
                        image_filename: "keep.png")
    end

    it "removes only the selected attachment" do
      visit edit_diary_entry_path(entry)

      expect(page).to have_css('img[src*="remove.png"]')
      expect(page).to have_css('img[src*="keep.png"]')

      check "remove_attachment_#{attachment_to_remove.id}"
      click_button "変更した内容で保存"

      expect(page).to have_current_path(diary_path(diary))
      expect(page).not_to have_css('img[src*="remove.png"]')
      expect(page).to have_css('img[src*="keep.png"]')
    end
  end

  it "returns to the diary without saving changes" do
    visit edit_diary_entry_path(entry)

    fill_in "本文", with: "保存しない本文"
    click_link "日記詳細へ戻る"

    expect(page).to have_current_path(diary_path(diary))
    expect(page).to have_content("編集前の本文")
    expect(page).not_to have_content("保存しない本文")
    expect(entry.reload.content).to eq("編集前の本文")
  end
end
