FactoryBot.define do
  factory :diary_attachment do
    association :diary_entry
    position { 0 }
    sequence(:discord_attachment_id) { |n| "123456789012345678#{n}" }

    trait :with_image do
      transient do
        image_filename { "sample.png" }
      end

      after(:create) do |attachment, evaluator|
        File.open(Rails.root.join("spec/fixtures/files/sample.png")) do |file|
          attachment.file.attach(
            io: file,
            filename: evaluator.image_filename,
            content_type: "image/png"
          )
        end
      end
    end
  end
end
