@EndUserText.label: 'Stock Report'
@Search.searchable: false
@ObjectModel.query.implementedBy: 'ABAP:ZSTOCK_REPORT_CLASS'
@UI.headerInfo:{typeName: 'Stock Report', typeNamePlural: 'Stock Report'}
define custom entity ZSTOCK_REPORT_CDS

{
      @UI.selectionField   : [{ position: 10 }]
      @Consumption.valueHelpDefinition: [{ entity: {name:'I_CompanyCodeVH', element: 'CompanyCode' } }]
      //      @Consumption.filter  : {mandatory: true}
      @UI.lineItem         : [{ position:10, label:'Company Code' }]
  key companycode          : bukrs;

      @UI.selectionField   : [{ position: 20 }]
      @Consumption.valueHelpDefinition: [{ entity: {name:'I_PlantStdVH', element: 'Plant' } }]
      //      @Consumption.filter  : {mandatory: true}
      @UI.lineItem         : [{ position:20, label:'Plant' }]
  key plantcode            : werks_d;
      @EndUserText.label   : 'Storage Location'
      @UI.selectionField   : [{ position: 30 }]
      @Consumption.valueHelpDefinition: [{ entity: {name:'I_StorageLocationStdVH', element: 'StorageLocation' } }]
      @Consumption.valueHelpDefinition: [{ additionalBinding: [{ element: 'Plant', localElement: 'plantcode' }]  }]
      @UI.lineItem         : [{ position:30, label:'Storage Location' }]
  key StorageLocation      : abap.char( 4 );

      //      @UI.selectionField: [{ position: 35 }]
      @Consumption.valueHelpDefinition: [{ entity: {name:'I_ProductType', element: 'ProductType' } }]
      @UI.lineItem         : [{ position:45, label:'Product Type' }]
  key Producttype          : abap.char( 4 );
      @EndUserText.label   : 'Product'
      @UI.selectionField   : [{ position: 40 }]
      @Consumption.valueHelpDefinition: [{ entity: {name:'I_ProductStdVH', element: 'Product' } }]
      @UI.lineItem         : [{ position:40, label:'Product' }]
  key product              : abap.char( 40 );

      @UI.lineItem         : [{ position:50, label:'Product name' }]
      productname          : abap.char( 80 );

      @UI.lineItem         : [{ position: 50, label: 'Base Unit of Measure' }]
      UNIT                 : abap.char(3);

      //      @UI.lineItem         : [{ position: 20, label: 'Long Discription' }]
      //      LONG_DESC            : abap.char(40);

      @UI.lineItem         : [{ position: 60, label: 'Unrestricted' }]
      Unrestricted         : abap.dec(31,3);

      @UI.lineItem         : [{ position: 70, label: 'Currency' }]
      Currency             : abap.char(3);

      @UI.lineItem         : [{ position: 80, label: 'Value Unrestricted' }]
      Value_Unrestricted   : abap.dec(17,2);

      @UI.lineItem         : [{ position: 90, label: 'Pack Size' }]
      Pack_Size            : abap.char(15);

      //      @UI.lineItem         : [{ position: 100, label: 'Pack Net weight' }]
      //      Pack_Net_weight      : abap.dec(15,3);
      @EndUserText.label   : 'Net Weight'
      @UI.lineItem         : [{ position: 110, label: 'Net Weight' }]
      UOM_Net_Weight       : abap.dec(15,3);

      @UI.lineItem         : [{ position: 120, label: 'Stock in Cases' }]
      Stock_in_Cases       : abap.dec(15,3);

      @UI.lineItem         : [{ position: 130, label: 'Stock in Net Weight' }]
      Stock_in_Net_Weight  : abap.dec(15,3);
      @EndUserText.label   : 'Gross Weight'
      @UI.lineItem         : [{ position: 140, label: 'Gross Weight' }]
      UOM_Gross_Weight     : abap.dec(15,3);

      @UI.lineItem         : [{ position: 150, label: 'Total Gross Weight' }]
      Total_Gross_Weight   : abap.dec(15,3);

      @UI.lineItem         : [{ position: 160, label: 'Blocked Stock' }]
      Blocked_Stock        : abap.dec(15,3);

      @UI.lineItem         : [{ position: 170, label: 'Value BlockedStock' }]
      Value_BlockedStock   : abap.dec(15,2);

      @UI.lineItem         : [{ position: 180, label: 'Plant Name' }]
      Plant_Name           : abap.char(30);

      @UI.lineItem         : [{ position: 200, label: 'Material Group' }]
      Material_Group       : abap.char(15);

      @UI.lineItem         : [{ position: 210, label: 'Descr. of Storage Loc.' }]
      Descr_of_Storage_Loc : abap.char(16);

}
