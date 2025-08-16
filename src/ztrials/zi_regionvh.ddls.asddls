@AccessControl.authorizationCheck: #PRIVILEGED_ONLY
@EndUserText.label: 'Region VH'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_RegionVH
  as select from I_RegionVH 
{

  key Region,
      Country
}
where
  Country = 'IN'
