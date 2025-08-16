CLASS zstock_report_class DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider. " use for rap report
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSTOCK_REPORT_CLASS IMPLEMENTATION.


  METHOD if_rap_query_provider~select.

    IF io_request->is_data_requested( ).

      DATA: lt_response    TYPE TABLE OF zstock_report_cds,
            ls_response    LIKE LINE OF lt_response,
            lt_responseout LIKE lt_response,
            ls_responseout LIKE LINE OF lt_responseout.

      DATA p_keydate TYPE d.


      DATA(lv_top)           = io_request->get_paging( )->get_page_size( ).
      DATA(lv_skip)          = io_request->get_paging( )->get_offset( ).
      DATA(lv_max_rows) = COND #( WHEN lv_top = if_rap_query_paging=>page_size_unlimited THEN 0
                                  ELSE lv_top ).

      TRY.
          DATA(lt_clause)        = io_request->get_filter( )->get_as_ranges( ).
        CATCH  cx_rap_query_filter_no_range INTO DATA(lv_cx_rap_query_filter).
          DATA(lv_catch)  = '1'.
      ENDTRY.

      DATA(lt_parameter)     = io_request->get_parameters( ).
      DATA(lt_fields)        = io_request->get_requested_elements( ).
      DATA(lt_sort)          = io_request->get_sort_elements( ).

      TRY.
          DATA(lt_filter_cond) = io_request->get_filter( )->get_as_ranges( ).
        CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option).
          lv_catch = '1'.
      ENDTRY.

      LOOP AT lt_filter_cond INTO DATA(ls_filter_cond).

        IF ls_filter_cond-name = 'STORAGELOCATION'.
          DATA(lt_lgort) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'PRODUCT'.
          DATA(lt_material) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'PLANTCODE'.
          DATA(lt_plant) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'COMPANYCODE'.
          DATA(lt_bukrs) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'BATCH'.
          DATA(lt_batch) = ls_filter_cond-range[].
*        ELSEIF  ls_filter_cond-name = 'PRODUCTTYPE'.
*          DATA(lt_producttype) = ls_filter_cond-range[].
        ENDIF.
      ENDLOOP.

      LOOP AT lt_material INTO DATA(ls_material).
        DATA lv_matnr TYPE c LENGTH 18.
        IF ls_material-low IS NOT INITIAL.
          lv_matnr = |{ ls_material-low ALPHA = IN }|.
          ls_material-low = lv_matnr.
          CLEAR lv_matnr.
        ENDIF.
        IF ls_material-high IS NOT INITIAL.
          lv_matnr = |{ ls_material-high ALPHA = IN }|.
          ls_material-high = lv_matnr.
          CLEAR lv_matnr.
        ENDIF.
        MODIFY lt_material FROM ls_material.
      ENDLOOP.

      p_keydate = cl_abap_context_info=>get_system_date( ).

      SELECT
      FROM i_materialstock_2 AS a
      LEFT JOIN I_Product AS b ON a~Material = b~Product
      LEFT JOIN I_ProductText AS c ON b~Product = c~Product AND c~Language = 'E'
      LEFT JOIN I_StorageLocation AS d ON d~Plant = a~Plant AND d~StorageLocation = a~StorageLocation
      LEFT JOIN I_Plant AS e ON e~Plant = a~Plant
      LEFT JOIN I_UnitOfMeasure AS f ON f~UnitOfMeasure = a~MaterialBaseUnit
      FIELDS a~CompanyCode, a~Plant, a~StorageLocation, a~Material,
      a~Batch, b~NetWeight, b~GrossWeight,
      b~ProductType, b~ProductGroup, c~ProductName,
      d~StorageLocationName,
      e~PlantName, f~UnitOfMeasure_E

      WHERE a~matldoclatestpostgdate <= @p_keydate  AND
      a~companycode IN  @lt_bukrs
      AND a~plant IN @lt_plant
      AND a~storagelocation IN @lt_lgort
      AND a~material IN @lt_material AND b~ProductType IN ( 'ZFRT' , 'ZSFG' )
      INTO TABLE @DATA(it) PRIVILEGED ACCESS.

      SELECT FROM i_product
      FIELDS Product, NetWeight, GrossWeight
      WHERE Product IN @lt_material
      INTO TABLE @DATA(it_matnr) PRIVILEGED ACCESS.

      "unrestricted
      SELECT FROM i_stockquantitycurrentvalue_2( p_displaycurrency = 'INR' )
      FIELDS
        product,
        plant,
        storagelocation,
        Currency,
        InventoryStockType, "07,
        ValuationAreaType, "1
        SUM( matlwrhsstkqtyinmatlbaseunit ) AS quantity,
        SUM( StockValueInCCCrcy ) AS value
        WHERE InventoryStockType = '01'
        AND ValuationAreaType = '1'
    GROUP BY product, plant, storagelocation, Currency, InventoryStockType, ValuationAreaType
    INTO TABLE @DATA(it_value)
    PRIVILEGED ACCESS.

      "blocked
      SELECT FROM i_stockquantitycurrentvalue_2( p_displaycurrency = 'INR' )
        FIELDS
          product,
          plant,
          storagelocation,
          Currency,
          InventoryStockType, "07,
          ValuationAreaType, "1
          SUM( matlwrhsstkqtyinmatlbaseunit ) AS quantity,
          SUM( StockValueInCCCrcy ) AS value
          WHERE InventoryStockType = '07'
          AND ValuationAreaType = '1'
      GROUP BY product, plant, storagelocation, Currency, InventoryStockType, ValuationAreaType
      INTO TABLE @DATA(it_value2)
      PRIVILEGED ACCESS.



      SORT it BY CompanyCode Plant StorageLocation Material.

      LOOP AT it INTO DATA(wa).

        ls_response-companycode = wa-companycode.
        ls_response-plantcode = wa-Plant.
        ls_response-product = wa-material.
        ls_response-StorageLocation = wa-storagelocation.
        ls_response-Producttype = wa-ProductType.
        ls_response-productname = wa-ProductName.
        ls_response-Material_Group = wa-ProductGroup.
        ls_response-unit = wa-UnitOfMeasure_E.
        ls_response-Plant_Name  = wa-PlantName.
        ls_response-UOM_Net_Weight  = wa-NetWeight.
        ls_response-UOM_Gross_Weight  = wa-GrossWeight.
        ls_response-Descr_of_Storage_Loc  = wa-StorageLocationName.
        COLLECT ls_response INTO lt_response.
        CLEAR: wa, ls_response.
      ENDLOOP.


      SELECT FROM I_ProductUnitsOfMeasure
      FIELDS Product , AlternativeUnit, QuantityDenominator, QuantityNumerator
*      FOR ALL ENTRIES IN @lt_response
      WHERE Product IN @lt_material" AND AlternativeUnit = @lt_response-unit
      INTO TABLE @DATA(it_packsize) PRIVILEGED ACCESS.


      LOOP AT lt_response INTO ls_response.

        LOOP AT it_packsize INTO DATA(wa_packsize) WHERE Product = ls_response-product AND ( AlternativeUnit = 'NAG' OR AlternativeUnit = 'CS' ).
          ls_response-Pack_Size = wa_packsize-QuantityNumerator.
        ENDLOOP.

        READ TABLE it_matnr INTO DATA(wa_matnr) WITH KEY Product = ls_response-product.
        IF wa_matnr IS NOT INITIAL.
          ls_response-UOM_Net_Weight = wa_matnr-NetWeight.
          ls_response-UOM_Gross_Weight = wa_matnr-GrossWeight.
        ENDIF.

        "unrestricted
        READ TABLE it_value INTO DATA(wa_value) WITH KEY Product = ls_response-product Plant = ls_response-plantcode StorageLocation = ls_response-StorageLocation.
        IF wa_value IS NOT INITIAL.
          ls_response-Unrestricted = wa_value-quantity.
          ls_response-Value_Unrestricted = wa_value-value.
        ENDIF.

        "blocked
        READ TABLE it_value2 INTO DATA(wa_value2) WITH KEY Product = ls_response-product Plant = ls_response-plantcode StorageLocation = ls_response-StorageLocation.
        IF wa_value2 IS NOT INITIAL.
          ls_response-Blocked_Stock = wa_value2-quantity.
          ls_response-Value_BlockedStock = wa_value2-value.
        ENDIF.

        IF ls_response-Pack_Size > 0 AND ls_response-Unrestricted > 0.
          ls_response-Stock_in_Cases = ls_response-Unrestricted / ls_response-Pack_Size.
        ENDIF.

        ls_response-Stock_in_Net_Weight  = ls_response-Pack_Size * ls_response-UOM_Net_Weight.
        ls_response-Total_Gross_Weight  = ls_response-Pack_Size * ls_response-UOM_Gross_Weight.
        ls_response-Currency = 'INR'.

        MODIFY lt_response FROM ls_response.
        CLEAR: ls_response, wa_value2, wa_packsize, wa_value, wa_matnr.", wa_movement
      ENDLOOP.


*      SORT lt_response BY plant Storage_Location Product.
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

    ENDIF.
  ENDMETHOD.
ENDCLASS.
