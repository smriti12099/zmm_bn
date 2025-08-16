CLASS zcl_gateentrylines_migo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    INTERFACES if_oo_adt_classrun .

*    CLASS-METHODS MigoJob.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_GATEENTRYLINES_MIGO IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

      DATA localMigoNo TYPE c LENGTH 10.

    DATA: lt_migo TYPE TABLE OF zgateentrylines,
          ls_migo TYPE zgateentrylines.

    IF localmigono = ''.

      SELECT FROM zgateentrylines AS a
         INNER JOIN i_materialdocumentitem_2 AS b ON a~documentno = b~PurchaseOrder AND a~documentitem = b~PurchaseOrderItem
          FIELDS a~documentno, a~documentitem, a~migono, a~migoitemno, b~MaterialDocument, b~MaterialDocumentItem
        INTO TABLE @DATA(lt_joined_data).
    ELSE.
      SELECT FROM zgateentrylines AS a
         INNER JOIN i_materialdocumentitem_2 AS b ON a~documentno = b~PurchaseOrder AND a~documentitem = b~PurchaseOrderItem
          FIELDS a~documentno, a~documentitem, a~migono, a~migoitemno, b~MaterialDocument, b~MaterialDocumentItem
         WHERE a~documentno = @localmigono
          INTO TABLE @lt_joined_data.

    ENDIF.

    LOOP AT lt_joined_data INTO DATA(wa_joined).
      CLEAR ls_migo.

      ls_migo-documentno   = wa_joined-documentno.
      ls_migo-documentitem       = wa_joined-documentitem.
      ls_migo-migono       = wa_joined-MaterialDocument.
      ls_migo-migoitemno   = wa_joined-MaterialDocumentItem.

      UPDATE zgateentrylines
         SET migono     = @ls_migo-migono,
             migoitemno = @ls_migo-migoitemno
         WHERE documentno = @ls_migo-documentno
           AND documentitem = @ls_migo-documentitem.

    ENDLOOP.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    DATA localMigoNo TYPE c LENGTH 10.

    DATA: lt_migo TYPE TABLE OF zgateentrylines,
          ls_migo TYPE zgateentrylines.

    IF localmigono = ''.

      SELECT FROM zgateentrylines AS a
         LEFT JOIN i_materialdocumentitem_2 AS b ON a~documentno = b~PurchaseOrder AND a~documentitem = b~PurchaseOrderItem
          FIELDS a~documentno, a~documentitem, a~migono, a~migoitemno, b~MaterialDocument, b~MaterialDocumentItem
        INTO TABLE @DATA(lt_joined_data).

    ELSE.

      SELECT FROM zgateentrylines AS a
         INNER JOIN i_materialdocumentitem_2 AS b ON a~documentno = b~PurchaseOrder AND a~documentitem = b~PurchaseOrderItem
          FIELDS a~documentno, a~documentitem, a~migono, a~migoitemno, b~MaterialDocument, b~MaterialDocumentItem
         WHERE a~documentno = @localmigono
          INTO TABLE @lt_joined_data.

    ENDIF.


    LOOP AT lt_joined_data INTO DATA(wa_joined).
      CLEAR ls_migo.

      ls_migo-documentno   = wa_joined-documentno.
      ls_migo-documentitem       = wa_joined-documentitem.
      ls_migo-migono       = wa_joined-MaterialDocument.
      ls_migo-migoitemno   = wa_joined-MaterialDocumentItem.

      UPDATE zgateentrylines
         SET migono     = @ls_migo-migono,
             migoitemno = @ls_migo-migoitemno
         WHERE documentno = @ls_migo-documentno
           AND documentitem = @ls_migo-documentitem.

    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
