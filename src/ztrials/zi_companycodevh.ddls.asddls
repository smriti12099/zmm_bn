@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Company Code Value Help CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_CompanyCodeVH
  as select from I_CompanyCodeVH
{

  key CompanyCode,
      CompanyCodeName

}
