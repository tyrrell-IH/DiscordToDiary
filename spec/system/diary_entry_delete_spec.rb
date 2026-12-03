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

      it "deletes only the selected entry and shows the diary"
    end

    context "when the entry is the last one in the diary" do
      it "deletes the diary and shows the diary list for the same month"
    end

    context "when deletion is canceled" do
      it "keeps the entry and stays on the diary detail page"
    end
  end

  context "when the viewer is logged in as another user" do
    let(:viewer) { FactoryBot.create(:user) }

    before do
      log_in_as(viewer)
    end

    it "does not show a delete button"
  end

  context "when the viewer is not logged in" do
    it "does not show a delete button"
  end
end
