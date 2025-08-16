CLASS zcl_test_daily_input DEFINITION PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.



CLASS ZCL_TEST_DAILY_INPUT IMPLEMENTATION.


   METHOD if_oo_adt_classrun~main.


    DATA: lt_response     TYPE TABLE OF ZDIP_REPORT_NEW,
          ls_response     LIKE LINE OF lt_response,
          lt_responseout  LIKE lt_response,
          ls_responseout  LIKE LINE OF lt_responseout.

        " Main dip input data
    SELECT FROM zdt_daily_input AS a
      LEFT JOIN i_product AS b ON LPAD( a~product, 18, '0' ) = b~product
      LEFT JOIN ZGateEntryLines AS C ON C~productcode = A~product
      FIELDS a~plant, a~pdate, a~product, a~tankno, a~tankdescription,
             a~tanksafecapacity, a~tankdipcm, a~qtymt, a~parcelunloaded,
             a~qtyunloaded, a~totalavlstock, a~bookstock, a~variance,
             b~BaseUnit , C~Billparqty, C~Billqty, C~migono, C~Productcode
      WHERE a~plant IS NOT INITIAL "and c~productcode = '1000000015'
      INTO TABLE @DATA(it)
      PRIVILEGED ACCESS.


    " LOOP and mapping logic
    LOOP AT it INTO DATA(wa).
      CLEAR: ls_response.

      ls_response-plant            = wa-plant.
      ls_response-pdate            = wa-pdate.
      ls_response-product          = wa-product.
      ls_response-tankno           = wa-tankno.
      ls_response-tankdescription  = wa-tankdescription.
      ls_response-tanksafecapacity = wa-tanksafecapacity.
      ls_response-tankdipcm        = wa-tankdipcm.
      ls_response-qtymt            = wa-qtymt.
      ls_response-totalavlstock    = wa-totalavlstock.
      ls_response-bookstock        = wa-bookstock.
      ls_response-variance         = wa-variance.
      ls_response-ProductUOM       = wa-BaseUnit.

      " Calculate qtyunloaded and parcelunloaded for current product only if Gateentryno is INITIAL

*      IF wa-migono is INITIAL.
      ls_response-qtyunloaded     = wa-Billqty.
      ls_response-parcelunloaded  = wa-billparqty.
*      ENDIF.

      APPEND ls_response TO lt_response.
    ENDLOOP.

    SORT lt_response BY plant.



  ENDMETHOD.
ENDCLASS.
