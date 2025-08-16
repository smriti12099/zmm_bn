@EndUserText.label: 'Supplier Trial Balance'
@Search.searchable: false
@ObjectModel.query.implementedBy: 'ABAP:ZCL_SUPPLIERTRIAL'
@UI.headerInfo: {typeName: 'Supplier Balances', typeNamePlural: 'Supplier'}
define custom entity ZSupplierTrial
  //  with parameters
  //    p_fromdate : vdm_v_start_date,
  //    p_todate   : vdm_v_end_date
{
      @Search.defaultSearchElement: true
      @UI.selectionField   : [{ position:20 }]
      @UI.lineItem         : [{ position:10, label:'Company Code' }]
      @Consumption.filter  : { mandatory: true }
      @Consumption.valueHelpDefinition: [{ entity: { element: 'CompanyCode', name: 'ZI_CompanyCodeVH'} }]
  key companycode          : bukrs;
      @UI.selectionField   : [{ position:50 }]
      @Consumption.valueHelpDefinition: [{ entity: { element: 'Supplier', name: 'I_Supplier_VH'} }]
      @UI.lineItem         : [{ position:40, label:'Supplier Code' }]
  key vendorcode           : lifnr;
      @Consumption.filter  : { mandatory: true }
      @UI.selectionField   : [{ position:10 }]
      @EndUserText.label   : 'Posting Date Range'
      postingdaterange     : datn;
      @EndUserText         : { label            : 'Supplier Account Group' }
      @UI.selectionField   : [{ position:30 }]
      @UI.lineItem         : [{ position:20, label:'Account Group' }]
      @Consumption.valueHelpDefinition: [{ entity: { element: 'SupplierAccountGroup', name: 'I_SupplierAccountGroupStdVH'} }]
      supplieraccountgroup : abap.char(4);
      @EndUserText.label   : 'Region'
      @UI.selectionField   : [{ position:40 }]
      @UI.lineItem         : [{ position:30, label:'Region' }]
      @Consumption.valueHelpDefinition: [{ entity: { element: 'Region', name: 'I_RegionVH'} }]
      region               : abap.char(3);
      @UI.lineItem         : [{ position:45, label:'Supplier Name' }]
      vendorname           : abap.char(80);
      @UI.lineItem         : [{ position:70, label:'Opening Balance' }]
      openingbalance       : abap.dec(15,2);
      @UI.lineItem         : [{ position:75, label:'Debit' }]
      debitbalance         : abap.dec(15,2);
      @UI.lineItem         : [{ position:80, label:'Credit' }]
      creditbalance        : abap.dec(15,2);
      @UI.lineItem         : [{ position:90, label:'Closing Balance' }]
      closingbalance       : abap.dec(15,2);
      @EndUserText.label   : 'GL Code'
      @UI.lineItem         : [{ position:100, label:'GL Code' }]
      GL_Code              : abap.char(10);
      @EndUserText.label   : 'GL Desc'
      @UI.lineItem         : [{ position:110, label:'GL Desc' }]
      GL_Description       : abap.char(50);

}
