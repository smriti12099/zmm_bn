CLASS zcl_excel_upload DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EXCEL_UPLOAD IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    DATA: lt_upload   TYPE TABLE OF zexcel_upload_tb,
      wa_upload   TYPE zexcel_upload_tb,
      wa_product  TYPE zproduct_table.

* Fetch data from source table
SELECT * FROM zexcel_upload_tb where 1 = 1 INTO TABLE @lt_upload.

* Transfer each record
LOOP AT lt_upload INTO wa_upload.

  CLEAR wa_product.

  wa_product-client              = sy-mandt.
  wa_product-product             = wa_upload-materialcode.
  wa_product-product_description = wa_upload-material_text.

  INSERT zproduct_table FROM @wa_product.

ENDLOOP.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    DATA: lt_upload   TYPE TABLE OF zexcel_upload_tb,
          wa_upload   TYPE zexcel_upload_tb,
          wa_product  TYPE zproduct_table.

* Fetch data from source table
SELECT * FROM zexcel_upload_tb where 1 = 1 INTO TABLE @lt_upload.

LOOP AT lt_upload INTO wa_upload.

  CLEAR wa_product.

  wa_product-client              = sy-mandt.
  wa_product-product             = wa_upload-materialcode.
  wa_product-product_description = wa_upload-material_text.

  INSERT zproduct_table FROM @wa_product.

  IF sy-subrc <> 0.
    out->write( |Could not insert: { wa_product-product }| ).
  ENDIF.

ENDLOOP.

 out->write( 'Transfer completed.' ).


  ENDMETHOD.
ENDCLASS.
