# Dollar amounts typed by the user. Keeps the original text so an invalid entry
# can be shown again, and accepts "$1,234.56" as well as "1234.56".
module MoneyInput
  extend ActiveSupport::Concern

  FORMAT = /\A\d{1,12}(\.\d{1,2})?\z/

  class_methods do
    def money_attribute(name)
      attr_reader :"#{name}_input"

      define_method(:"#{name}=") do |value|
        instance_variable_set(:"@#{name}_input", value.to_s.strip)
      end

      # nil when the text is not a valid amount
      define_method(name) do
        cleaned = public_send(:"#{name}_input").to_s.delete("$, ")
        cleaned.to_d if cleaned.match?(FORMAT)
      end

      validates name, presence: { message: "must be a number of dollars, such as 1,250.00" }
    end
  end
end
