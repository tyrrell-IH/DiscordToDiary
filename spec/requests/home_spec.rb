require 'rails_helper'

RSpec.describe "Home", type: :request do
  before do
    OmniAuth.config.test_mode = true
  end

  after do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:discord] = nil
  end

  describe "GET /" do
    context "when the viewer is logged in" do
      let(:user) { FactoryBot.create(:user) }

      it "redirects to the viewer's diary list" do
        log_in_as(user)

        get root_path

        expect(response).to have_http_status(:found)
        expect(response).to redirect_to(user_diaries_path(user))
      end
    end

    context "when the viewer is not logged in" do
      it "redirects to the login page" do
        get root_path

        expect(response).to have_http_status(:found)
        expect(response).to redirect_to(login_path)
      end
    end
  end
end
