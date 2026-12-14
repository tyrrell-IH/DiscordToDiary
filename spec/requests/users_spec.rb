require "rails_helper"

RSpec.describe "Users", type: :request do
  describe "GET /users" do
    it "returns a successful response" do
      FactoryBot.create(:diary, visibility: :everyone)

      get users_path, headers: { "Turbo-Frame" => "user-selection" }

      expect(response).to have_http_status(:ok)
    end

    it "shows a message when no users are available" do
      get users_path, headers: { "Turbo-Frame" => "user-selection" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("選択できるユーザーがいません。")
    end

    context "when a user is selected" do
      let(:user) { FactoryBot.create(:user) }

      it "redirects to the selected user's diary list" do
        FactoryBot.create(:diary, user: user, visibility: :everyone)

        get users_path, params: { user_id: user.id }

        expect(response).to have_http_status(:found)
        expect(response).to redirect_to(user_diaries_path(user))
      end

      it "returns 404 when the selected user is not a candidate" do
        FactoryBot.create(:diary, user: user, visibility: :only_me)

        get users_path, params: { user_id: user.id }

        expect(response).to have_http_status(:not_found)
      end

      it "returns 404 when the selected user does not exist" do
        nonexistent_id = FactoryBot.create(:user).id
        User.find(nonexistent_id).destroy!

        get users_path, params: { user_id: nonexistent_id }

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "PATCH /users" do
    let!(:user) do
      FactoryBot.create(:user, default_visibility: :unconfigured)
    end

    let(:headers) do
      { "Turbo-Frame" => "default-visibility" }
    end

    before do
      OmniAuth.config.test_mode = true
    end

    after do
      OmniAuth.config.test_mode = false
      OmniAuth.config.mock_auth[:discord] = nil
    end

    context "when the viewer is logged in" do
      before do
        log_in_as(user)
      end

      %w[everyone members_only only_me].each do |visibility|
        it "updates the default visibility to #{visibility}" do
          patch users_path,
                params: {
                  user: { default_visibility: visibility }
                },
                headers: headers

          expect(response).to have_http_status(:ok)
          expect(user.reload.default_visibility).to eq(visibility)

          assert_select "turbo-frame#default-visibility"
        end
      end

      it "updates only the logged-in user's default visibility" do
        another_user = FactoryBot.create(
          :user,
          default_visibility: :members_only
        )
        original_name = user.discord_user_name

        patch users_path,
              params: {
                user_id: another_user.id,
                user: {
                  id: another_user.id,
                  default_visibility: "only_me",
                  discord_user_name: "changed_name"
                }
              },
              headers: headers

        expect(response).to have_http_status(:ok)

        expect(user.reload.default_visibility).to eq("only_me")
        expect(user.discord_user_name).to eq(original_name)

        expect(another_user.reload.default_visibility).to eq("members_only")
      end

      %w[unconfigured invalid].each do |visibility|
        it "rejects #{visibility} without changing the setting" do
          user.update!(default_visibility: :members_only)

          expect {
            patch users_path,
                  params: {
                    user: { default_visibility: visibility }
                  },
                  headers: headers
          }.not_to change { user.reload.default_visibility }

          expect(response).to have_http_status(:unprocessable_content)
          expect(response.body).to include("公開範囲の指定が不正です。")
        end
      end

      it "shows an error when saving fails" do
        allow(User).to receive(:find_by)
                         .with(id: user.id)
                         .and_return(user)

        allow(user).to receive(:update).and_return(false)

        expect {
          patch users_path,
                params: {
                  user: { default_visibility: "only_me" }
                },
                headers: headers
        }.not_to change { user.reload.default_visibility }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include(
                                   "保存できませんでした。もう一度選択してください。"
                                 )
      end
    end

    context "when the viewer is not logged in" do
      it "returns 404 without changing the setting" do
        expect {
          patch users_path,
                params: {
                  user: { default_visibility: "only_me" }
                },
                headers: headers
        }.not_to change { user.reload.default_visibility }

        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
