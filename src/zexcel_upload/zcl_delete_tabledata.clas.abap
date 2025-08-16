CLASS zcl_delete_tabledata DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .


  PUBLIC SECTION.
   INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_DELETE_TABLEDATA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

*    DELETE FROM zexcel_upload_tb WHERE materialcode IS NOT INITIAL  .

*    delete from zproduct_table where product is not INITIAL.

  ENDMETHOD.
ENDCLASS.
