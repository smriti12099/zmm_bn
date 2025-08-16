@EndUserText.label: 'Materials List'
//@Search.searchable: true
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MATERIALS_LIST'
@UI.headerInfo : { typeName : 'Materials List Report'  ,
                   typeNamePlural : 'Materials List Report'
                    }

define custom entity ZMaterials_List_cds
{
      @UI.facet                   : [{ purpose: #STANDARD ,
                     type         : #IDENTIFICATION_REFERENCE  ,
                     position     : 1 ,
                     label        : 'MATNR' }]

      @UI.selectionField          : [{ position: 1 }]
      @UI.lineItem                : [{ position: 2 , label: 'Material Number' }]
      @EndUserText.label          : 'Product'
      //            @Search.defaultSearchElement: true
  key PRODUCT                     : abap.char(40);

      //            @Search.defaultSearchElement: true
      @UI.selectionField          : [{ position: 2 }]
      @UI.lineItem                : [{ position: 20 , label: 'Plant' }]
      @EndUserText.label          : 'Plant'
  key PLANT                       : abap.char(5);

      @UI.lineItem                : [{ position: 130 , label: 'Storage Location' }]
      @Consumption.filter.hidden  : true
  key STORAGELOCATION             : abap.char(10);

      @UI.lineItem                : [{ position: 120 , label: 'Distribution Channel' }]
      @Consumption.filter.hidden  : false
  key PRODUCTDISTRIBUTIONCHNL     : abap.char(10);


      @UI.lineItem                : [{ position: 1 , label: 'Old Material Number' }]
      @Consumption.filter.hidden  : true
      PRODUCTOLDID                : abap.char(40);

      @UI.lineItem                : [{ position: 10 , label: 'Material Description' }]
      @Consumption.filter.hidden  : true
      PRODUCTDESCRIPTION          : abap.char(100);
      
      @UI.lineItem                : [{ position: 10.2 , label: 'Material Long Description' }]
      @Consumption.filter.hidden  : true
      PRODUCTLongDESCRIPTION          : abap.char(100);

      @UI.lineItem                : [{ position:11  , label: 'Creation Date' }]
      //  @Consumption.filter.hidden  : true
      @UI.selectionField          : [{ position: 5 }]
      @EndUserText.label          : 'Creation Date'
      CREATIONDATE                : abap.dats;


      @UI.lineItem                : [{ position: 30 , label: 'Plant Name' }]
      @Consumption.filter.hidden  : true
      PLANTNAME                   : abap.char(40);

      @UI.lineItem                : [{ position: 40 , label: 'Material UOM' }]
      @Consumption.filter.hidden  : true
      BASEUNIT                    : abap.char(3);

      @UI.lineItem                : [{ position: 50 , label: 'Material Type' }]
      @Consumption.filter.hidden  : false
      @EndUserText.label          : 'Material Type'
      PRODUCTTYPE                 : abap.char(10);

      @UI.lineItem                : [{ position: 60 , label: 'Material Type Description' }]
      @Consumption.filter.hidden  : true
      MATERIALTYPENAME            : abap.char(40);

      @UI.lineItem                : [{ position: 70 , label: 'Material Group' }]
      //    @Consumption.filter.hidden  : true
      @UI.selectionField          : [{ position: 4 }]
      @EndUserText.label          : 'Material Group'
      PRODUCTGROUP                : abap.char(10);

      @UI.lineItem                : [{ position: 80 , label: 'Material Group Description' }]
      @Consumption.filter.hidden  : true
      MATERIALGROUPTEXT           : abap.char(50);

      @UI.lineItem                : [{ position: 90 , label: 'Gross Weight' }]
      @Consumption.filter.hidden  : true
      GROSSWEIGHT                 : abap.dec(13,2);

      @UI.lineItem                : [{ position: 100 , label: 'Net Weight' }]
      @Consumption.filter.hidden  : true
      NETWEIGHT                   : abap.dec(13,2);

      @UI.lineItem                : [{ position: 110 , label: 'Sales Organization' }]
      @Consumption.filter.hidden  : false
      PRODUCTSALESORG             : abap.char(10);



      @UI.lineItem                : [{ position: 140 , label: 'Price' }]
      @Consumption.filter.hidden  : true
      STANDARDPRICE               : abap.dec(13,2);

      @UI.lineItem                : [{ position: 150 , label: 'Valuation Class' }]
      @Consumption.filter.hidden  : false
      VALUATIONCLASS              : abap.char(4);

      @UI.lineItem                : [{ position: 160 , label: 'Valuation Class Description' }]
      @Consumption.filter.hidden  : true
      VALUATIONCLASSDESCRIPTION   : abap.char(40);

      @UI.lineItem                : [{ position: 170 , label: 'QM Indicator' }]
      @Consumption.filter.hidden  : true
      HASPOSTTOINSPECTIONSTOCK    : abap.char(1);

      @UI.lineItem                : [{ position: 180 , label: 'HSN Code' }]
   //   @Consumption.filter.hidden  : true
      @EndUserText.label          : 'HSN Code'
      @UI.selectionField          : [{ position: 6 }]
      CONSUMPTIONTAXCTRLCODE      : abap.char(10);

      @UI.lineItem                : [{ position: 185 , label: 'Account Assignment Group' }]
      @Consumption.filter.hidden  : false
      ACCOUNTDETNPRODUCTGROUP     : abap.char(2);

      @UI.lineItem                : [{ position: 190 , label: 'Price Control' }]
      @Consumption.filter.hidden  : true
      INVENTORYVALUATIONPROCEDURE : abap.char(1);




      @UI.lineItem                : [{ position: 200 , label: 'Procurement Type' }]
      @Consumption.filter.hidden  : true
      PROCUREMENTTYPE             : abap.char(1);

      @UI.lineItem                : [{ position: 210 , label: 'MRP Type' }]
      @Consumption.filter.hidden  : false
      MRPTYPE                     : abap.char(2);

      @UI.lineItem                : [{ position: 220 , label: 'MRP Group' }]
      @Consumption.filter.hidden  : false
      MRPGROUP                    : abap.char(4);

      @UI.lineItem                : [{ position: 230 , label: 'MRP Controller' }]
      @Consumption.filter.hidden  : false
      MRPRESPONSIBLE              : abap.char(3);

      @UI.lineItem                : [{ position: 240 , label: 'Lot Size' }]
      @Consumption.filter.hidden  : true
      LOTSIZINGPROCEDURE          : abap.char(2);

      @UI.lineItem                : [{ position: 250 , label: 'Reorder Point' }]
      @Consumption.filter.hidden  : true
      REORDERTHRESHOLDQUANTITY    : abap.dec(13,3);

      @UI.lineItem                : [{ position: 260 , label: 'Safety Stock' }]
      @Consumption.filter.hidden  : true
      SAFETYSTOCKQUANTITY         : abap.dec(13,3);

      @UI.lineItem                : [{ position: 270 , label: 'Maximum Stock Level' }]
      @Consumption.filter.hidden  : true
      MAXIMUMSTOCKQUANTITY        : abap.dec(13,3);

      @UI.lineItem                : [{ position: 280 , label: 'Min Lot Size' }]
      @Consumption.filter.hidden  : true
      MINIMUMLOTSIZEQUANTITY      : abap.dec(13,3);

      @UI.lineItem                : [{ position: 290 , label: 'Availablity Check' }]
      @Consumption.filter.hidden  : true
      AVAILABILITYCHECKTYPE       : abap.char(2);

      @UI.lineItem                : [{ position: 300 , label: 'Plant-sp.matl status of MRP' }]
      @Consumption.filter.hidden  : true
      PROFILECODE                 : abap.char(2);

      @UI.lineItem                : [{ position: 310 , label: 'Cross-Plant Material Status' }]
      @Consumption.filter.hidden  : true
      CROSSPLANTSTATUS            : abap.char(2);

      @UI.lineItem                : [{ position: 320 , label: 'DF-Plant Level' }]
      @Consumption.filter.hidden  : true
      ISMARKEDFORDELETION         : abap.char(1);
      
      @UI.lineItem                : [{ position: 320 , label: 'Batch Status' }]
      @Consumption.filter.hidden  : true
      BatchStatus                 : abap.char(3);
      
      @UI.lineItem                : [{ position: 320 , label: 'Material Deletion Flagged at Client Level' }]
      @Consumption.filter.hidden  : true
      DeletionFlagg               : abap.char(1);

      @UI.lineItem                : [{ position: 260 , label: 'X-distr.chain status' }]
      @Consumption.filter.hidden  : true
      SALESSTATUS                 : abap.char(2);

      @UI.lineItem                : [{ position: 260 , label: 'X-distr.chain Valid from' }]
      @Consumption.filter.hidden  : true
      SALESSTATUSVALIDITYDATE     : abap.dats;

//      @UI.selectionField          : [{ position: 2.1 }]
      @UI.lineItem                : [{ position: 21 , label: 'Company Code' }]
      @EndUserText.label          : 'Company Code'
      COMPANYCODE                 : abap.char(4);

}
