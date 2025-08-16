CLASS zcl_delete DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_DELETE IMPLEMENTATION.


  METHOD  if_oo_adt_classrun~main.

    DATA lv_docnum TYPE c LENGTH 10.
    lv_docnum = '5105600432'.
    DELETE FROM zdt_pur_reg_new WHERE supplierinvoice = @lv_docnum.

    DELETE FROM zdt_pur_reg_new WHERE supplierinvoice = @lv_docnum.

    DELETE FROM zdt_pur_reg_new WHERE supplierinvoice IS NOT INITIAL.


  ENDMETHOD.
ENDCLASS.
