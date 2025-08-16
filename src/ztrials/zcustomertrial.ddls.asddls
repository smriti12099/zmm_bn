@EndUserText.label: 'Customer Trial Balance'
@Search.searchable: false
@ObjectModel.query.implementedBy: 'ABAP:ZCL_CUSTOMERTRIAL'
@UI.headerInfo: {typeName: 'Customer Balances', typeNamePlural: 'Customer'}
define custom entity ZCustomerTrial
  with parameters
    p_fromdate : vdm_v_start_date,
    p_todate   : vdm_v_end_date
{
      @Search.defaultSearchElement: true
      @UI.selectionField   : [{ position:10 }]
      @UI.lineItem         : [{ position:10, label:'Company Code' }]
      @Consumption.valueHelpDefinition: [{ entity: { element: 'CompanyCode', name: 'ZI_CompanyCodeVH'} }]
       @Consumption.filter  : { mandatory: true }
  key companycode          : bukrs;
      @EndUserText.label   : 'Customer Code'
      @UI.selectionField   : [{ position:40 }]
      @Consumption.valueHelpDefinition: [{ entity: { element: 'Customer', name: 'I_Customer_VH'} }]
      @UI.lineItem         : [{ position:40, label:'Customer Code' }]
  key customercode         : abap.char(10);
      @EndUserText.label   : 'Customer Account Group'
      @UI.selectionField   : [{ position:20 }]
      @UI.lineItem         : [{ position:20, label:'Account Group' }]
      @Consumption.valueHelpDefinition: [{ entity: { element: 'CustomerAccountGroup', name: 'I_CustomerAccountGroupStdVH'} }]
      customeraccountgroup : abap.char(4);
      @EndUserText.label   : 'Region'
      @UI.selectionField   : [{ position:30 }]
      @UI.lineItem         : [{ position:30, label:'Region' }]
      @Consumption.valueHelpDefinition: [{ entity: { element: 'Region', name: 'I_RegionVH'} }]
      region               : abap.char(3);
      @EndUserText.label   : 'District Name'
      //      @UI.selectionField   : [{ position:70 }]
 //     @UI.lineItem         : [{ position:35, label:'District' }]
//      districtname         : abap.char(40);
      @UI.lineItem         : [{ position:45, label:'Customer Name' }]
      customername         : abap.char(80);
      @UI.lineItem         : [{ position:70, label:'Opening Balance' }]
      openingbalance       : abap.dec(15,2);
      @UI.lineItem         : [{ position:75, label:'Debit' }]
      debitbalance         : abap.dec(15,2);
      @UI.lineItem         : [{ position:80, label:'Credit' }]
      creditbalance        : abap.dec(15,2);
      @UI.lineItem         : [{ position:90, label:'Closing Balance' }]
      closingbalance       : abap.dec(15,2);
      AdjustmentDrCr       : abap.dec(15,2);
      PaymentDr            : abap.dec(15,2);
      PaymentCr            : abap.dec(15,2);
      BillingDr            : abap.dec(15,2);
      CreditMemoCr         : abap.dec(15,2);
      DirectInvoiceDr      : abap.dec(15,2);
      AdvanceAmountCr      : abap.dec(15,2);
      @EndUserText.label   : 'GL Code'
      @UI.lineItem         : [{ position:120, label:'GL Code' }]
      GL_Code              : abap.char(10);
      @EndUserText.label   : 'GL Desc'
      @UI.lineItem         : [{ position:130, label:'GL Desc' }]
      GL_Description       : abap.char(50);
       postingdaterange     : datn;
}
