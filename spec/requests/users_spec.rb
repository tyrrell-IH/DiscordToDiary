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
end
