class BorrowerSerializer < ActiveModel::Serializer
  attributes :id, :id_card_number, :name, :email
end