@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Gate Entry Header Projection View'
@ObjectModel.semanticKey: [ 'Gateentryno' ]
@Search.searchable: true
define root view entity ZC_GateEntryHeader 
  provider contract transactional_query
  as projection on ZR_GateEntryHeader as GateEntryHeader
{
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.90 
    @UI.connectedFields: [{label: 'Token Number'}]
    @EndUserText.label : 'Token No.'
    key Gateentryno,
    @UI.connectedFields: [{label: 'Entry Date'}]
    @EndUserText.label : 'Entry Date'
    Entrydate,
    Plant,
    @EndUserText.label : 'Gate Outward'
    Gateoutward,
    @EndUserText.label : 'Entry Type'
    Entrytype,
    Gateentrytypedesc,
    @EndUserText.label : 'Operator Name'
    Operatorname,
    @EndUserText.label : 'Transport Mode'
    Transportmode,
    @EndUserText.label : 'GR Date'
    Grdate,
    @EndUserText.label : 'GR No.'
    Grno,
    @EndUserText.label : 'Vehicle No.'
    Vehicleno,
    
    @EndUserText.label : 'Vehicle Reporting Date'
    Vehrepdate,
    
    @EndUserText.label : 'Vehicle Reporting Time'
    Vehreptime,
    
    @EndUserText.label : 'Gate In Date'
    Gateindate,
    
    @EndUserText.label : 'Gate In Time'
    Gateintime,
    
    @EndUserText.label : 'Transporter Name'
    Transportername,
    
    @EndUserText.label : 'Driver Name'
    Drivername,
    
    @EndUserText.label : 'Driver License No.'
    Driverlicenseno,
    
    @EndUserText.label : 'Driver No.'
    Driverno,
    
    @EndUserText.label : 'Gate Out Date'
    Gateoutdate,
    
    @EndUserText.label : 'Gate Out Time'
    Gateouttime,
    
    @EndUserText.label : 'Remarks'
    Remarks,
    
    @EndUserText.label : 'Gross Weight'
    Grosswt,
    
    @EndUserText.label : 'Tare Weight'
    Tarewt,
    
    @EndUserText.label : 'Net Weight'
    Netwt,
    
    @EndUserText.label : 'Slip No.'
    Slipno,
    
    @EndUserText.label : 'Total Lines'
    Totallines,
    
    @EndUserText.label : 'Cancelled'
    Cancelled,
    
    @EndUserText.label : 'Invoice No.'
    Invoiceno,
    
    @EndUserText.label : 'Sales Order/STO No'
    Sto_num,
    
    @EndUserText.label : 'Invoice Date'
    Invoicedate,
    Lrno,
    Lrdate,
   @EndUserText.label : 'Gate No.'
    Gateno,
    
    @EndUserText.label : 'Bill Amount'
    Billamount,
    
    @EndUserText.label : 'Purpose'
    Purpose,
    
    @EndUserText.label : 'Weighbridge Required'
    Weighbridgereq,
    
    @EndUserText.label : 'Pre Weight'
    Preweight,
    
    @EndUserText.label : 'Pre Sample Required'
    Presamplereq,
    
    @EndUserText.label : 'Vehicle Registration No.'
    Vehiclergnno,
    
    @EndUserText.label : 'Insurance Validity'
    Insurancevalidity,
    
    @EndUserText.label : 'Insurance No.'
    Insuranceno,
    
    @EndUserText.label : 'PUC Validity'
    Pucvalidity,
    
    @EndUserText.label : 'PUC No.'
    Pucno,
    
    @EndUserText.label : 'Carrying Capacity'
    Carryingcapacity,
    
    @EndUserText.label : 'Transporter Bulity LR'
    Transporterbulitylr,
    
    @EndUserText.label : 'Loose Item in Body'
    Looseiteminbody,
    
    @EndUserText.label : 'Loose Item in Cabin'
    Looseitemincabn,
    
    @EndUserText.label : 'Fitness Certificate No.'
    Fcno,
    
    @EndUserText.label : 'Fitness Certificate Validity'
    Fcvalidity,
    
    @EndUserText.label : 'Alcohol Condition of Driver'
    Alcoholconditiondriver,
    
    @EndUserText.label : 'Stock Transfer Invoice'
    Stocktransferinv,
    
    @EndUserText.label : 'Reference Document No.'
    Refdocno,
    
    @EndUserText.label : 'Weighbridge Slip No.'
    Wbrgslipno,
    
    @EndUserText.label : 'Supplier E-Way Bill No.'
    Supewaybillno,
    
    @EndUserText.label : 'Supplier Delivery Challan'
    Supdlchallan,
    
    @EndUserText.label : 'Stock Transfer Challan'
    Stocktransferchallan,
    
    @EndUserText.label : 'Vehicle Insurance'
    Vehicleinsurance,
    
    @EndUserText.label : 'Vehicle RC'
    Vehiclerc,
    
    @EndUserText.label : 'Vehicle PUC'
    Vehiclepuc,
    
    @EndUserText.label : 'Driver License'
    Drvierlicense,
    
    @EndUserText.label : 'Transporter LR'
    Transporterlr,
    
    @EndUserText.label : 'Automatic Weighbridge'
    Automaticweighbridge,
    
    @EndUserText.label : 'QC Required'
    QCrequired,
    
    @EndUserText.label : 'QC Not Required'
    QCnotrequired,
    
    @EndUserText.label : 'QC Confirmed'
    QCconfirmed,
    
    @EndUserText.label : 'Manual Weighbridge'
    Manualweighbridge,
    
    @EndUserText.label : 'Dedicated for Edible Oil'
    Dedicatedforedibleoil,
    
    @EndUserText.label : 'Paint Outside the Body'
    Paintoutsidethebody,
    
    @EndUserText.label : 'Presence of Rust'
    Presenceofrust,
    
    @EndUserText.label : 'Presence of Moisture'
    Presenceofmoisture,
    
    @EndUserText.label : 'Presence of Smell'
    Presenceofsmell,
    
    @EndUserText.label : 'Presence of Foreign Matter'
    Presenceofforeignmatter,
    
    @EndUserText.label : 'Seal Provision at Top'
    Sealprovisionattop,
    
    @EndUserText.label : 'Seal Provision at Bottom'
    Sealprovisionatbottom,
    
    @EndUserText.label : 'Weather for Loading'
    Weatherforloading,
    
    @EndUserText.label : 'QC Accept'
    QCaccept,
    
    @EndUserText.label : 'QC Reject'
    QCreject,
    
    @EndUserText.label : 'Vehicle Acceptable as per Buyer'
    Vehacceptasbuyer,
    
    @EndUserText.label : 'Token Incomplete'
    Tokenincomplete,
    
    @EndUserText.label : 'Token Complete'
    Tokencomplete,
    
    @EndUserText.label : 'Allow Gate Entry'
    Allowgateentry,
    
    @EndUserText.label : 'Disallow Gate Entry'
    Disallowgateentry,
    
    @EndUserText.label : 'Supplier Invoice'
    Supplierinvoice,
    
    @EndUserText.label : 'Fitness Certificate'
    Fitnesscertificate,
    
    @EndUserText.label : 'Reason for Rejection'
    Reasonrejection,
    
    @EndUserText.label : 'Time Difference In/Out'
    Timediffinout,
    
    @EndUserText.label : 'Created By'
    CreatedBy,
    
    @EndUserText.label : 'Created At'
    CreatedAt,
    
    @EndUserText.label : 'Last Changed By'
    LastChangedBy,
    
    @EndUserText.label : 'Last Changed At'
    LastChangedAt,
    
    @EndUserText.label : 'Local Last Changed At'
    LocalLastChangedAt,

    @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GATETIMEDIFF'
    @EndUserText.label: 'Difference'
    virtual Timedifference : abap.int2,
    /* Associations */
    _GateEntryLines : redirected to composition child ZC_GateEntryLines,
    _GateBillingLines : redirected to composition child ZC_BILLINGLINES
  
}
