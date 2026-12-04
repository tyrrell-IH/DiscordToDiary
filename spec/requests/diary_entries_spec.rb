require 'rails_helper'

RSpec.describe "DiaryEntries", type: :request do
  let!(:diary_owner) { FactoryBot.create(:user) }
  let!(:diary) { FactoryBot.create(:diary, user: diary_owner) }
  let!(:entry) { FactoryBot.create(:diary_entry,
                                   diary: diary,
                                   content: "テスト") }

  before do
    OmniAuth.config.test_mode = true
  end

  after do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:discord] = nil
  end

  describe "GET /diary_entries/:id/edit" do
    context "when the viewer is the owner" do
      it "returns 200" do
        log_in_as(entry.diary.user)
        get edit_diary_entry_path(entry)

        expect(response).to have_http_status(:ok)
        assert_select "h1.diary-entry-edit-title", text: "投稿を編集"
        assert_select 'textarea[name="diary_entry[content]"]',
                      text: entry.content
      end
    end

    context "when the viewer is logged in as another user" do
      let(:viewer) { FactoryBot.create(:user) }

      it "returns 404" do
        log_in_as(viewer)
        get edit_diary_entry_path(entry)

        expect(response).to have_http_status(:not_found)
      end
    end

    context "when the viewer is not logged in" do
      it "returns 404" do
        get edit_diary_entry_path(entry)

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "PATCH /diary_entries/:id" do
    describe "authorization" do
      context "when the viewer is logged in as another user" do
        let(:viewer) { FactoryBot.create(:user) }
        it "returns 404" do
          log_in_as(viewer)

          patch diary_entry_path(entry),
                params: {
                  diary_entry: { content: "散歩しました" }
                }

          expect(entry.reload.content).to eq("テスト")
          expect(response).to have_http_status(:not_found)
        end
      end

      context "when the viewer is not logged in" do
        it "returns 404" do
          patch diary_entry_path(entry),
                params: {
                  diary_entry: { content: "散歩しました" }
                }

          expect(entry.reload.content).to eq("テスト")
          expect(response).to have_http_status(:not_found)
        end
      end
    end

    context "when the viewer is the owner" do
      before do
        log_in_as(diary_owner)
      end

      it "updates the content and redirects to the diary" do
        patch diary_entry_path(entry),
              params: {
                diary_entry: { content: "散歩しました" }
              }

        expect(entry.reload.content).to eq("散歩しました")
        expect(response).to have_http_status(:see_other)
        expect(response).to redirect_to(diary_path(entry.diary))
      end

      context "when attachments are selected for removal" do
        let!(:attachment_to_remove) do
          FactoryBot.create(:diary_attachment, diary_entry: entry, position: 0)
        end

        let!(:attachment_to_keep) do
          FactoryBot.create(:diary_attachment, diary_entry: entry, position: 1)
        end

        it "removes only the selected attachment" do
          patch diary_entry_path(entry),
                params: {
                  diary_entry: { content: entry.content },
                  remove_attachment_ids: [ attachment_to_remove.id ]
                }

          expect(DiaryAttachment.exists?(attachment_to_remove.id)).to be false
          expect(DiaryAttachment.exists?(attachment_to_keep.id)).to be true
          expect(response).to have_http_status(:see_other)
          expect(response).to redirect_to(diary_path(entry.diary))
        end
      end

      context "when no attachments are selected for removal" do
        let!(:attachment) do
          FactoryBot.create(:diary_attachment, diary_entry: entry, position: 0)
        end

        it "updates the content without removing attachments" do
          patch diary_entry_path(entry),
                params: {
                  diary_entry: { content: "散歩しました" }
                }

          expect(entry.reload.content).to eq("散歩しました")
          expect(DiaryAttachment.exists?(attachment.id)).to be true
          expect(response).to have_http_status(:see_other)
          expect(response).to redirect_to(diary_path(entry.diary))
        end
      end

      context "when an attachment belongs to another entry" do
        let!(:another_entry) do
          FactoryBot.create(:diary_entry, diary: entry.diary)
        end

        let!(:another_attachment) do
          FactoryBot.create(:diary_attachment,
                            diary_entry: another_entry,
                            position: 0)
        end

        it "does not remove the attachment belonging to another entry" do
          patch diary_entry_path(entry),
                params: {
                  diary_entry: { content: entry.content },
                  remove_attachment_ids: [ another_attachment.id ]
                }

          expect(response).to have_http_status(:see_other)
          expect(DiaryAttachment.exists?(another_attachment.id)).to be true
        end
      end

      context "when the content and all attachments are removed" do
        let!(:attachment) do
          FactoryBot.create(:diary_attachment,
                            diary_entry: entry,
                            position: 0)
        end

        it "keeps the entry and diary even when they have no content or attachments" do
          diary_id = entry.diary_id

          patch diary_entry_path(entry),
                params: {
                  diary_entry: { content: "" },
                  remove_attachment_ids: [ attachment.id ]
                }

          expect(response).to have_http_status(:see_other)
          expect(DiaryEntry.exists?(entry.id)).to be true
          expect(Diary.exists?(diary_id)).to be true
          expect(entry.reload.content).to eq("")
          expect(entry.diary_attachments).to be_empty
        end
      end
    end
  end

  describe "DELETE /diary_entries/:id" do
    context "when the viewer is the owner" do
      before do
        log_in_as(diary_owner)
      end

      context "when other entries remain in the diary" do
        let!(:another_entry) do
          FactoryBot.create(:diary_entry, diary: diary)
        end

        it "deletes only the specified entry and redirects to the diary" do
          expect {
            delete diary_entry_path(entry)
          }.to change(DiaryEntry, :count).by(-1)

          expect(DiaryEntry.exists?(entry.id)).to be false
          expect(DiaryEntry.exists?(another_entry.id)).to be true
          expect(Diary.exists?(diary.id)).to be true

          expect(response).to have_http_status(:see_other)
          expect(response).to redirect_to(diary_path(diary))
          expect(flash[:notice]).to eq("投稿を削除しました")
        end
      end

      context "when the entry is the last one in the diary" do
        it "deletes the entry and diary and redirects to the diary list for the same month" do
          diary_month = diary.date.strftime("%Y-%m")

          expect {
            delete diary_entry_path(entry)
          }.to change(DiaryEntry, :count).by(-1)
                                         .and change(Diary, :count).by(-1)

          expect(DiaryEntry.exists?(entry.id)).to be false
          expect(Diary.exists?(diary.id)).to be false

          expect(response).to have_http_status(:see_other)
          expect(response).to redirect_to(
                                user_diaries_path(diary_owner, diary_month: diary_month)
                              )
        end
      end

      context "when the entry has attachments" do
        let!(:attachment) do
          FactoryBot.create(:diary_attachment, diary_entry: entry)
        end

        it "deletes the associated attachment along with the entry" do
          expect {
            delete diary_entry_path(entry)
          }.to change(DiaryAttachment, :count).by(-1)

          expect(DiaryEntry.exists?(entry.id)).to be false
          expect(DiaryAttachment.exists?(attachment.id)).to be false
        end
      end
    end

    context "when the viewer is logged in as another user" do
      let(:viewer) { FactoryBot.create(:user) }

      let!(:attachment) do
        FactoryBot.create(:diary_attachment, diary_entry: entry)
      end

      it "returns 404 and does not delete the entry, diary, or attachment" do
        log_in_as(viewer)

        delete diary_entry_path(entry)

        expect(response).to have_http_status(:not_found)

        expect(DiaryEntry.exists?(entry.id)).to be true
        expect(Diary.exists?(diary.id)).to be true
        expect(DiaryAttachment.exists?(attachment.id)).to be true
      end
    end

    context "when the viewer is not logged in" do
      let!(:attachment) do
        FactoryBot.create(:diary_attachment, diary_entry: entry)
      end

      it "returns 404 and does not delete the entry, diary, or attachment" do
        delete diary_entry_path(entry)

        expect(response).to have_http_status(:not_found)

        expect(DiaryEntry.exists?(entry.id)).to be true
        expect(Diary.exists?(diary.id)).to be true
        expect(DiaryAttachment.exists?(attachment.id)).to be true
      end
    end
  end
end
