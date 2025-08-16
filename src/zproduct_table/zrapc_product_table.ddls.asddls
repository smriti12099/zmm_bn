@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZRAPC_PRODUCT_TABLE
  provider contract transactional_query
  as projection on ZRAPR_PRODUCT_TABLE
{
  key Product,
  ProductDescription,
  brandcode,
  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt
  
}
