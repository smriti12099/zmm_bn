@Metadata.allowExtensions: true
@EndUserText.label: 'Manage Brands Details'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_TABLE_BRAND_NEW
  provider contract transactional_query
  as projection on ZR_TABLE_BRAND_NEW
{
  key Brandcode,
  Brandtag,
  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt
  
}
