require "rails_helper"

RSpec.describe "Header menu", type: :system do
  describe "opening and closing the menu" do
    before do
      visit login_path
    end

    it "opens and closes the menu when the button is clicked" do
      expect(page).not_to have_css("#header-menu-panel")
      expect(page).to have_css(
                        'button.site-header-menu-button[aria-expanded="false"]'
                      )

      find("button.site-header-menu-button").click

      expect(page).to have_css("#header-menu-panel")
      expect(page).to have_css(
                        'button.site-header-menu-button[aria-expanded="true"]'
                      )

      find("button.site-header-menu-button").click

      expect(page).not_to have_css("#header-menu-panel")
      expect(page).to have_css(
                        'button.site-header-menu-button[aria-expanded="false"]'
                      )
    end

    it "closes the menu when clicking outside" do
      find("button.site-header-menu-button").click

      expect(page).to have_css("#header-menu-panel")

      find("h1").click

      expect(page).not_to have_css("#header-menu-panel")
      expect(page).to have_css(
                        'button.site-header-menu-button[aria-expanded="false"]'
                      )
    end

    it "closes the menu and focuses the button when Escape is pressed" do
      menu_button = find("button.site-header-menu-button")
      menu_button.click

      expect(page).to have_css("#header-menu-panel")

      menu_button.send_keys(:tab)

      expect(page).to have_css(
                        '#header-menu-panel a:focus',
                        text: "ログイン"
                      )

      find("#header-menu-panel a:focus").send_keys(:escape)

      expect(page).not_to have_css("#header-menu-panel")
      expect(page).to have_css(
                        'button.site-header-menu-button[aria-expanded="false"]:focus'
                      )
    end
  end

  describe "menu items" do
    context "when the viewer is not logged in" do
      it "shows the login link" do
        visit login_path

        find("button.site-header-menu-button").click

        within("#header-menu-panel") do
          expect(page).to have_link("ログイン", href: login_path)
          expect(page).not_to have_link("ホーム")
          expect(page).not_to have_button("ログアウト")
        end
      end
    end

    context "when the viewer is logged in" do
      let!(:user) { FactoryBot.create(:user) }

      before do
        OmniAuth.config.test_mode = true
        log_in_as(user)
      end

      after do
        OmniAuth.config.test_mode = false
        OmniAuth.config.mock_auth[:discord] = nil
      end

      it "shows the home link and logout button" do
        find("button.site-header-menu-button").click

        within("#header-menu-panel") do
          expect(page).to have_link("ホーム", href: root_path)
          expect(page).to have_button("ログアウト")
          expect(page).not_to have_link("ログイン")
        end
      end
    end
  end
end
