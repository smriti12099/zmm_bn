CLASS zcl_materials_list DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MATERIALS_LIST IMPLEMENTATION.


  METHOD if_rap_query_provider~select.

**    IF io_request->is_data_requested( ).

    DATA: lt_response    TYPE TABLE OF ZMaterials_List_cds,
          ls_response    LIKE LINE OF lt_response,
          lt_responseout LIKE lt_response,
          ls_responseout LIKE LINE OF lt_responseout.

    DATA(lv_top)           = io_request->get_paging( )->get_page_size( ).
    DATA(lv_skip)          = io_request->get_paging( )->get_offset( ).
    DATA(lv_max_rows) = COND #( WHEN lv_top = if_rap_query_paging=>page_size_unlimited THEN 0
                                ELSE lv_top ).

    TRY.
        DATA(lt_clause) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option).
        DATA(lv_catch) = '1'.
    ENDTRY.
    DATA(lt_parameter)     = io_request->get_parameters( ).
    DATA(lt_fields)        = io_request->get_requested_elements( ).
    DATA(lt_sort)          = io_request->get_sort_elements( ).

    lv_max_rows = lv_skip + lv_top.
    IF lv_skip > 0.
      lv_skip = lv_skip + 1.
    ENDIF.


    TRY.
        DATA(lt_filter_cond) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range INTO lx_no_sel_option.
        lv_catch = '1'.
    ENDTRY.



    LOOP AT lt_filter_cond INTO DATA(ls_filter_cond).
      IF ls_filter_cond-name = 'PLANT'.
        DATA(ls_Plant) = ls_filter_cond-range[].
      ENDIF.

      IF ls_filter_cond-name = 'PRODUCT'.
        DATA(lt_Product) = ls_filter_cond-range[].
      ENDIF.

      IF ls_filter_cond-name = 'PRODUCTTYPE'.
        DATA(lt_Product_type) = ls_filter_cond-range[].
      ENDIF.

      IF ls_filter_cond-name = 'PRODUCTGROUP'.
        DATA(lt_Product_group) = ls_filter_cond-range[].
      ENDIF.

      IF ls_filter_cond-name = 'CREATIONDATE'.
        DATA(lt_creation_date) = ls_filter_cond-range[].
      ENDIF.

      IF ls_filter_cond-name = 'COMPANYCODE'.
        DATA(lt_company_code) = ls_filter_cond-range[].
      ENDIF.

      IF ls_filter_cond-name = 'CONSUMPTIONTAXCTRLCODE'.
        DATA(lt_hsn_code) = ls_filter_cond-range[].
      ENDIF.

       IF ls_filter_cond-name = 'PRODUCTSALESORG'.
        DATA(lt_salesorg) = ls_filter_cond-range[].
      ENDIF.

        IF ls_filter_cond-name = 'PRODUCTDISTRIBUTIONCHNL'.
        DATA(lt_distchanal) = ls_filter_cond-range[].
      ENDIF.

        IF ls_filter_cond-name = 'MRPTYPE'.
        DATA(lt_MRPType) = ls_filter_cond-range[].
      ENDIF.

       IF ls_filter_cond-name = 'MRPGROUP'.
        DATA(lt_MRPGroup) = ls_filter_cond-range[].
      ENDIF.

       IF ls_filter_cond-name = 'MRPRESPONSIBLE'.
        DATA(lt_MRPResponsible) = ls_filter_cond-range[].
      ENDIF.

       IF ls_filter_cond-name = 'ACCOUNTDETNPRODUCTGROUP'.
        DATA(lt_Accountdentprodgrp) = ls_filter_cond-range[].
      ENDIF.

      IF ls_filter_cond-name = 'VALUATIONCLASS'.
        DATA(lt_ValuationClass) = ls_filter_cond-range[].
      ENDIF.

    ENDLOOP.


    """"""""""""""""""""""""""START OF SELECTION""""""""""""""""""""""""""""""""""""""""""

    SELECT FROM i_product AS a
    LEFT JOIN i_productdescription AS b ON a~product = b~product AND b~Language = 'E'
    LEFT JOIN i_productplantbasic AS c ON a~product = c~Product
    LEFT JOIN i_productsalesdelivery AS d ON d~Product = a~Product
    LEFT JOIN i_productstoragelocationbasic AS e ON e~product = a~product AND c~plant = e~Plant
    LEFT JOIN i_productsupplyplanning AS h ON h~product = c~Product AND h~plant = c~Plant
    LEFT JOIN i_plant AS j ON j~Plant = c~Plant AND j~Language = 'E'
    LEFT JOIN i_producttypetext AS k ON k~ProductType = a~ProductType AND k~Language = 'E'
    LEFT JOIN I_ProductGroupText_2 AS l ON l~ProductGroup = a~ProductGroup AND l~Language = 'E'
    LEFT JOIN I_UnitOfMeasure AS m ON m~UnitOfMeasure = a~BaseUnit
    LEFT JOIN ztable_plant AS n ON n~plant_code = c~Plant
FIELDS
a~product , a~ProductType , a~BaseUnit , a~productoldid ,a~GrossWeight , a~NetWeight , a~CreationDate , a~ProductGroup ,
a~CrossPlantStatus , a~SalesStatus , a~salesstatusvaliditydate , a~IsMarkedForDeletion as DelitionFlag,
b~product AS prod , b~ProductDescription ,
c~Plant , c~ProcurementType , c~consumptiontaxctrlcode , c~AvailabilityCheckType , c~ProfileCode, c~IsMarkedForDeletion , c~IsBatchManagementRequired,
d~ProductSalesOrg, d~ProductDistributionChnl , d~accountdetnproductgroup  ,
e~storagelocation ,
h~MRPType , h~MRPGroup , h~MRPResponsible , h~LotSizingProcedure , h~ReorderThresholdQuantity ,
h~SafetyStockQuantity , h~MaximumStockQuantity , h~MinimumSafetyStockQuantity ,h~MinimumLotSizeQuantity ,
j~PlantName ,
k~MaterialTypeName ,
l~ProductGroupName ,
m~UnitOfMeasure_E ,
n~comp_code
WHERE a~CreationDate IN @lt_creation_date
AND a~ProductGroup IN @lt_Product_group
AND a~ProductType IN @lt_Product_type
AND c~Product IN @lt_product
AND c~plant IN @ls_plant
AND n~comp_code IN @lt_company_code
AND c~ConsumptionTaxCtrlCode IN @lt_hsn_code
and d~ProductSalesOrg IN @lt_salesorg
and d~ProductDistributionChnl IN @lt_distchanal
and h~MRPType IN @lt_MRPType
and h~MRPGroup IN @lt_MRPGroup
and h~MRPResponsible IN @lt_MRPResponsible
and d~AccountDetnProductGroup IN @lt_Accountdentprodgrp
INTO TABLE @DATA(it_final)
PRIVILEGED ACCESS.



    SELECT  FROM I_ProductValuationBasic AS a
    LEFT JOIN i_prodvaluationclasstxt AS b ON b~ValuationClass = a~ValuationClass AND b~Language = 'E'
    FIELDS a~inventoryvaluationprocedure,
    a~movingaverageprice,
    a~product,
    a~standardprice ,
    a~ValuationArea ,
    a~ValuationClass ,
    b~valuationclassdescription
      WHERE a~inventoryvaluationprocedure IN ( 'S', 'V' )
      AND a~ValuationArea IN @ls_plant
      AND a~Product IN @lt_product
      and a~ValuationClass IN @lt_ValuationClass
      INTO TABLE @DATA(it_price2) PRIVILEGED ACCESS.

****************************** Logic added by vinay *******************************
   SELECT FROM i_product AS a
   left join zproduct_table as b on a~Product = b~product
   FIELDS a~product , b~product_description
       WHERE a~Product IN @lt_product
    INTO TABLE @DATA(it_Productlongtext)
    PRIVILEGED ACCESS.

    SELECT FROM i_productinsptypesetting AS a
    FIELDS a~Product ,
           a~Plant ,
           a~HasPostToInspectionStock
    WHERE a~Plant IN @ls_plant
    AND a~Product IN @lt_product
    INTO TABLE @DATA(it_qm2)
    PRIVILEGED ACCESS.

    SORT it_final BY Plant Product.
*    DELETE ADJACENT DUPLICATES FROM it_final COMPARING Product Plant.

    LOOP AT it_final ASSIGNING FIELD-SYMBOL(<wa_final>).

      READ TABLE it_price2 INTO DATA(wa_price) WITH KEY product = <wa_final>-product ValuationArea = <wa_final>-Plant .

      IF sy-subrc = 0 .
        IF wa_price-inventoryvaluationprocedure = 'V'.
          ls_response-standardprice = wa_price-StandardPrice.
        ELSE.
          ls_response-standardprice = wa_price-StandardPrice.
        ENDIF.


        ls_response-valuationclass = wa_price-valuationclass .
        ls_response-valuationclassdescription = wa_price-ValuationClassDescription .
        ls_response-inventoryvaluationprocedure = wa_price-inventoryvaluationprocedure .

        CLEAR : wa_price.
      ENDIF.

      READ TABLE it_qm2 INTO DATA(wa_qm2) WITH KEY product = <wa_final>-product Plant = <wa_final>-Plant .
      IF wa_qm2-HasPostToInspectionStock IS NOT INITIAL.
        ls_response-hasposttoinspectionstock = wa_qm2-HasPostToInspectionStock.
        CLEAR : wa_qm2.
      ENDIF.

      SHIFT <wa_final>-Product LEFT DELETING LEADING '0'.

      ls_response-product = <wa_final>-Product.
      ls_response-producttype = <wa_final>-ProductType.
      ls_response-baseunit = <wa_final>-UnitOfMeasure_E.
      ls_response-productoldid = <wa_final>-productoldid.
      ls_response-productdescription = <wa_final>-ProductDescription.

      if <wa_final>-IsBatchManagementRequired = 'X'.
        ls_response-BatchStatus = 'YES'.
      else.
        ls_response-BatchStatus = 'NO'.
      endif.
      ls_response-DeletionFlagg = <wa_final>-DelitionFlag.
      Read Table it_productlongtext into data(wa_productlongtext) with key product = <wa_final>-product.

      IF sy-subrc = 0.
        ls_response-PRODUCTLongDESCRIPTION = wa_productlongtext-product_description.
      ELSE.
        ls_response-PRODUCTLongDESCRIPTION = ''.
      ENDIF.

      ls_response-plant = <wa_final>-plant.
      ls_response-creationdate = <wa_final>-CreationDate.
      ls_response-productgroup = <wa_final>-ProductGroup.
      ls_response-grossweight = <wa_final>-GrossWeight.
      ls_response-netweight = <wa_final>-NetWeight.
      ls_response-productdistributionchnl = <wa_final>-productdistributionchnl .
      ls_response-productsalesorg = <wa_final>-productsalesorg.
      ls_response-storagelocation = <wa_final>-StorageLocation.
      ls_response-procurementtype = <wa_final>-procurementtype.
      ls_response-mrptype = <wa_final>-MRPType.
      ls_response-mrpgroup = <wa_final>-MRPgroup.
      ls_response-mrpresponsible = <wa_final>-MRPResponsible.
      ls_response-lotsizingprocedure = <wa_final>-lotsizingprocedure.
      ls_response-reorderthresholdquantity = <wa_final>-reorderthresholdquantity.
      ls_response-safetystockquantity = <wa_final>-SafetyStockQuantity.
      ls_response-maximumstockquantity = <wa_final>-MaximumStockQuantity.
      ls_response-minimumlotsizequantity = <wa_final>-MinimumLotSizeQuantity.
      ls_response-availabilitychecktype = <wa_final>-AvailabilityCheckType.
      ls_response-profilecode = <wa_final>-ProfileCode.
      ls_response-crossplantstatus = <wa_final>-CrossPlantStatus.
      ls_response-ismarkedfordeletion = <wa_final>-IsMarkedForDeletion.
      ls_response-salesstatus = <wa_final>-SalesStatus.
      ls_response-salesstatusvaliditydate = <wa_final>-SalesStatusValidityDate.
      ls_response-consumptiontaxctrlcode = <wa_final>-consumptiontaxctrlcode .
      ls_response-accountdetnproductgroup = <wa_final>-accountdetnproductgroup .
      ls_response-plantname = <wa_final>-PlantName.
      ls_response-materialtypename = <wa_final>-MaterialTypeName.
      ls_response-materialgrouptext = <wa_final>-ProductGroupName.
      ls_response-companycode = <wa_final>-comp_code.

      APPEND ls_response TO lt_response.
      CLEAR ls_response.
    ENDLOOP.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    SORT lt_response BY product plant  productsalesorg productdistributionchnl storagelocation productgroup.

    LOOP AT lt_sort INTO DATA(ls_sort).
      CASE ls_sort-element_name.
        WHEN 'PRODUCT'.
          SORT lt_response BY product ASCENDING.
          IF ls_sort-descending = abap_true.
            SORT lt_response BY product DESCENDING.
          ENDIF.
        WHEN 'PLANT'.
          SORT lt_response BY plant ASCENDING.
          IF ls_sort-descending = abap_true.
            SORT lt_response BY plant DESCENDING.
          ENDIF.

        WHEN 'PRODUCTSALESORG'.
          SORT lt_response BY productsalesorg ASCENDING.
          IF ls_sort-descending = abap_true.
            SORT lt_response BY productsalesorg DESCENDING.
          ENDIF.

        WHEN 'PRODUCTDISTRIBUTIONCHNL'.
          SORT lt_response BY productdistributionchnl ASCENDING.
          IF ls_sort-descending = abap_true.
            SORT lt_response BY productdistributionchnl  DESCENDING.
          ENDIF.

        WHEN 'STORAGELOCATION'.
          SORT lt_response BY storagelocation ASCENDING.
          IF ls_sort-descending = abap_true.
            SORT lt_response BY storagelocation DESCENDING.
          ENDIF.


        WHEN 'PRODUCTGROUP'.
          SORT lt_response BY productgroup ASCENDING.
          IF ls_sort-descending = abap_true.
            SORT lt_response BY productgroup DESCENDING.
          ENDIF.

      ENDCASE.
    ENDLOOP.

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


  ENDMETHOD.
ENDCLASS.
