CLASS zdaily_dip_report DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .
  PUBLIC SECTION.
          INTERFACES if_rap_query_provider.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZDAILY_DIP_REPORT IMPLEMENTATION.


METHOD if_rap_query_provider~select.
*    IF io_request->is_data_requested( ).

*      DATA: lt_response    TYPE TABLE OF zdt_daily_input,
      DATA: lt_response    TYPE TABLE OF ZDIP_REPORT_NEW,
            ls_response    LIKE LINE OF lt_response,
            lt_responseout LIKE lt_response,
            ls_responseout LIKE LINE OF lt_responseout.

      DATA(lv_top)           = io_request->get_paging( )->get_page_size( ).
      DATA(lv_skip)          = io_request->get_paging( )->get_offset( ).
      DATA(lv_max_rows) = COND #( WHEN lv_top = if_rap_query_paging=>page_size_unlimited THEN 0
                                  ELSE lv_top ).

*      DATA(lt_clause)        = io_request->get_filter( )->get_as_ranges( ).
      DATA(lt_parameter)     = io_request->get_parameters( ).
      DATA(lt_fields)        = io_request->get_requested_elements( ).
      DATA(lt_sort)          = io_request->get_sort_elements( ).

      TRY.
          DATA(lt_filter_cond) = io_request->get_filter( )->get_as_ranges( ).
        CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option).
        clear lx_no_sel_option.
      ENDTRY.


      LOOP AT lt_filter_cond INTO DATA(ls_filter_cond).
        IF ls_filter_cond-name = 'PLANT'.
          DATA(lt_plant) = ls_filter_cond-range[].
        ELSEIF ls_filter_cond-name = 'PDATE'.
          DATA(lt_Date) = ls_filter_cond-range[].
        ENDIF.
      ENDLOOP.

    select from zdt_daily_input  as a "zi_daily_input
        left join i_product as b  ON LPAD( a~product, 18, '0' ) = b~product  "on a~product = b~Product
        fields a~plant, a~pdate, a~product, a~tankno, a~tankdescription, a~tanksafecapacity, a~tankdipcm, a~qtymt, a~parcelunloaded,
               a~qtyunloaded, a~totalavlstock, a~bookstock, a~variance , b~BaseUnit     "diptime
           where plant is NOT INITIAL
           into table @data(it)
           PRIVILEGED ACCESS.



********************************************************* LOOP's
      LOOP AT it INTO DATA(wa).
           ls_response-plant = wa-plant.
           ls_response-pdate = wa-pdate.
           ls_response-product = wa-product.
           ls_response-tankno = wa-tankno.
           ls_response-tankdescription = wa-tankdescription.
           ls_response-tanksafecapacity = wa-tanksafecapacity.
           ls_response-tankdipcm = wa-tankdipcm.
           ls_response-qtymt = wa-qtymt.
           ls_response-parcelunloaded = wa-parcelunloaded.
           ls_response-qtyunloaded = wa-qtyunloaded.
           ls_response-totalavlstock = wa-totalavlstock.
           ls_response-bookstock = wa-bookstock.
           ls_response-variance = wa-variance.
*           ls_response-product_uom = wa-BaseUnit.
           ls_response-ProductUOM = wa-BaseUnit.

        APPEND ls_response TO lt_response.

*     modify zdt_daily_input from @ls_response.
clear : ls_response.

      ENDLOOP.


      SORT lt_response BY plant.
      lv_max_rows = lv_skip + lv_top.
      IF lv_skip > 0.
        lv_skip = lv_skip + 1.
      ENDIF.

      CLEAR lt_responseout.
      LOOP AT lt_response ASSIGNING FIELD-SYMBOL(<lfs_out_line_item>) FROM lv_skip TO lv_max_rows.
        ls_responseout = <lfs_out_line_item>.
        APPEND ls_responseout TO lt_responseout.
      ENDLOOP.

      io_response->set_total_number_of_records( lines( lt_response ) ).
      io_response->set_data( lt_responseout ).


*    ENDIF.
  ENDMETHOD.
ENDCLASS.
