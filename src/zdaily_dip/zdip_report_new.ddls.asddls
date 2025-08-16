@EndUserText.label: 'Daily Dip Report'
@ObjectModel.query.implementedBy: 'ABAP:ZDAILY_DIP_REPORT'
@Metadata.allowExtensions: true
@UI.headerInfo: {
    typeName: 'Lines',
    typeNamePlural: 'Lines'
}
define custom entity ZDIP_REPORT_NEW
{
  key plant           : abap.char(4);
  key tankno          : abap.char(10);
  key product         : abap.char(10);
  key pdate           : abap.dats ;
  tankdescription     : abap.char(30);
  tanksafecapacity    : abap.dec(10,3);
  tankmaximumcapacity : abap.dec(10,3);
  tankdipcm           : abap.dec(13,3);
  qtymt               : abap.dec(10,3);
  parcelunloaded      : abap.char(10);
  qtyunloaded         : abap.dec(13,3);
  totalavlstock       : abap.dec(20,5);
  diptime             : abp_creation_tstmpl;
  bookstock           : abap.dec(10,3);
  variance            : abap.dec(10,3);
  ProductUOM          : abap.char(6);
  created_by          : abp_creation_user;
  created_at          : abp_creation_tstmpl;
  last_changed_by     : abp_locinst_lastchange_user;
  last_changed_at     : abp_locinst_lastchange_tstmpl;
  
}
