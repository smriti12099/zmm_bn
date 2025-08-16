CLASS zcl_data_move DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

  PRIVATE SECTION.
    METHODS calculate_time_diff
      IMPORTING
        iv_gatein      TYPE string
        iv_gateout     TYPE string
      RETURNING
        VALUE(rv_diff) TYPE string.

ENDCLASS.



CLASS ZCL_DATA_MOVE IMPLEMENTATION.


  METHOD calculate_time_diff.
*    DATA: lv_hour_in       TYPE i,
*          lv_min_in        TYPE i,
*          lv_sec_in        TYPE i,
*          lv_hour_out      TYPE i,
*          lv_min_out       TYPE i,
*          lv_sec_out       TYPE i,
*          lv_total_sec_in  TYPE i,
*          lv_total_sec_out TYPE i,
*          lv_diff_sec      TYPE i,
*          lv_hours         TYPE n LENGTH 2,
*          lv_mins          TYPE n LENGTH 2,
*          lv_secs          TYPE n LENGTH 2.
*
*    " Extract hours, minutes, and seconds from the input format HHMMSS
*    lv_hour_in = CONV i( iv_gatein(2) ). " First 2 characters for hours
*    lv_min_in = CONV i( iv_gatein+2(2) ). " Next 2 characters for minutes
*    lv_sec_in = CONV i( iv_gatein+4(2) ). " Last 2 characters for seconds
*
*    lv_hour_out = CONV i( iv_gateout(2) ). " First 2 characters for hours
*    lv_min_out = CONV i( iv_gateout+2(2) ). " Next 2 characters for minutes
*    lv_sec_out = CONV i( iv_gateout+4(2) ). " Last 2 characters for seconds
*
*    " Calculate total seconds from midnight for gate-in and gate-out
*    lv_total_sec_in = ( lv_hour_in * 3600 ) + ( lv_min_in * 60 ) + lv_sec_in.
*    lv_total_sec_out = ( lv_hour_out * 3600 ) + ( lv_min_out * 60 ) + lv_sec_out.
*
*    " Handle overnight gate out (next day)
*    IF lv_total_sec_out < lv_total_sec_in.
*      lv_total_sec_out = lv_total_sec_out + 86400. " Add 24 hours in seconds
*    ENDIF.
*
*    " Calculate difference in seconds
*    lv_diff_sec = lv_total_sec_out - lv_total_sec_in.
*
*    " Convert difference into total hours, mins, seconds (hours may exceed 24)
*    lv_hours = lv_diff_sec DIV 3600.
*    lv_mins = ( lv_diff_sec MOD 3600 ) DIV 60.
*    lv_secs = lv_diff_sec MOD 60.
*
** Format the result as HH:MM:SS
**    rv_diff = |{ lv_hours WIDTH = 2 PAD = '0' }:{ lv_mins WIDTH = 2 PAD = '0' }:{ lv_secs WIDTH = 2 PAD = '0' }|.
*    rv_diff = |{ lv_hours }:{ lv_mins }:{ lv_secs }|.

  ENDMETHOD.


METHOD if_apj_dt_exec_object~get_parameters.
    " Return the supported selection parameters here
*    et_parameter_def = VALUE #(
*      ( selname = 'S_ID'    kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 10 param_text = 'My ID'                                      changeable_ind = abap_true )
*      ( selname = 'P_DESCR' kind = if_apj_dt_exec_object=>parameter     datatype = 'C' length = 80 param_text = 'My Description'   lowercase_ind = abap_true changeable_ind = abap_true )
*      ( selname = 'P_COUNT' kind = if_apj_dt_exec_object=>parameter     datatype = 'I' length = 10 param_text = 'My Count'                                   changeable_ind = abap_true )
*      ( selname = 'P_SIMUL' kind = if_apj_dt_exec_object=>parameter     datatype = 'C' length =  1 param_text = 'My Simulate Only' checkbox_ind = abap_true  changeable_ind = abap_true )
*    ).
*
*    " Return the default parameters values here
*    et_parameter_val = VALUE #(
*      ( selname = 'S_ID'    kind = if_apj_dt_exec_object=>select_option sign = 'I' option = 'EQ' low = '4711' )
*      ( selname = 'P_DESCR' kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = 'My Default Description' )
*      ( selname = 'P_COUNT' kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = '200' )
*      ( selname = 'P_SIMUL' kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = abap_true )
*    ).
  ENDMETHOD.


 METHOD if_apj_rt_exec_object~execute.

    data : var_test type string.
    DATA: lt_data  TYPE TABLE OF zgateentryheader,
          lv_count TYPE i.


if var_test = ''.
 SELECT FROM zgateentryheader
      FIELDS *
        where 1 = 1
      INTO TABLE @lt_data.
else.
    SELECT FROM zgateentryheader
      FIELDS *
      where gateentryno = @var_test       " in ( '1700000042' )
      INTO TABLE @lt_data.
endif.


    IF lt_data IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT lt_data INTO DATA(ls_entry).

    IF ls_entry-gateouttime = '000000'.
        ls_entry-timediffinout = '00:00:00'.
    ELSE.
        DATA(lv_debug_gatein) = CONV string( ls_entry-gateintime ).
        DATA(lv_debug_gateout) = CONV string( ls_entry-gateouttime ).

*        ls_entry-timediffinout2 = calculate_time_diff(
*          iv_gatein  = lv_debug_gatein
*          iv_gateout = lv_debug_gateout
*        ).

        DATA: lv_hour_in       TYPE i,
              lv_min_in        TYPE i,
              lv_sec_in        TYPE i,
              lv_hour_out      TYPE i,
              lv_min_out       TYPE i,
              lv_sec_out       TYPE i,
              lv_total_sec_in  TYPE i,
              lv_total_sec_out TYPE i,
              lv_diff_sec      TYPE i,
              lv_hour_str TYPE string,
              lv_hours TYPE string,
              lv_mins  TYPE n LENGTH 2,
              lv_secs  TYPE n LENGTH 2.

        lv_hour_in = CONV i( lv_debug_gatein(2) ).
        lv_min_in = CONV i( lv_debug_gatein+2(2) ).
        lv_sec_in = CONV i( lv_debug_gatein+4(2) ).

        lv_hour_out = CONV i( lv_debug_gateout(2) ).
        lv_min_out = CONV i( lv_debug_gateout+2(2) ).
        lv_sec_out = CONV i( lv_debug_gateout+4(2) ).

        lv_total_sec_in = ( lv_hour_in * 3600 ) + ( lv_min_in * 60 ) + lv_sec_in.
        lv_total_sec_out = ( lv_hour_out * 3600 ) + ( lv_min_out * 60 ) + lv_sec_out.


DATA(lv_days_diff) = ls_entry-gateoutdate - ls_entry-gateindate.

IF lv_days_diff > 0.
  lv_total_sec_out = lv_total_sec_out + lv_days_diff * 86400.
ENDIF.

IF lv_total_sec_out < lv_total_sec_in.
  lv_total_sec_out = lv_total_sec_out + 86400.
ENDIF.


        lv_diff_sec = lv_total_sec_out - lv_total_sec_in.

        lv_hours = lv_diff_sec DIV 3600.
        lv_mins = ( lv_diff_sec MOD 3600 ) DIV 60.
        lv_secs = lv_diff_sec MOD 60.

IF lv_hours < 10.
  lv_hour_str = |0{ lv_hours }|.
ELSE.
  lv_hour_str = lv_hours.
ENDIF.

data(rv_diff) = |{ lv_hour_str }:{ lv_mins WIDTH = 2 PAD = '0' }:{ lv_secs WIDTH = 2 PAD = '0' }|.
ls_entry-timediffinout = rv_diff.

      ENDIF.

      MODIFY zgateentryheader FROM @ls_entry.
      ADD 1 TO lv_count.

    ENDLOOP.

    COMMIT WORK.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    data : var_test type string.
    DATA: lt_data  TYPE TABLE OF zgateentryheader,
          lv_count TYPE i.


if var_test = ''.
 SELECT FROM zgateentryheader
      FIELDS *
        where 1 = 1
      INTO TABLE @lt_data.
else.
    SELECT FROM zgateentryheader
      FIELDS *
      where gateentryno = @var_test       " in ( '1700000042' )
      INTO TABLE @lt_data.
endif.


    IF lt_data IS INITIAL.
      out->write( 'No records found with empty timediffinout.' ).
      RETURN.
    ENDIF.

    out->write( |Processing { lines( lt_data ) } records...| ).

    LOOP AT lt_data INTO DATA(ls_entry).

    IF ls_entry-gateouttime = '000000'.
        ls_entry-timediffinout = '00:00:00'.
    ELSE.
        DATA(lv_debug_gatein) = CONV string( ls_entry-gateintime ).
        DATA(lv_debug_gateout) = CONV string( ls_entry-gateouttime ).
        out->write( |DEBUG - Processing entry { ls_entry-gateentryno }| ).
        out->write( |DEBUG - GateIn: { lv_debug_gatein }| ).
        out->write( |DEBUG - GateOut: { lv_debug_gateout }| ).

*        ls_entry-timediffinout2 = calculate_time_diff(
*          iv_gatein  = lv_debug_gatein
*          iv_gateout = lv_debug_gateout
*        ).

        DATA: lv_hour_in       TYPE i,
              lv_min_in        TYPE i,
              lv_sec_in        TYPE i,
              lv_hour_out      TYPE i,
              lv_min_out       TYPE i,
              lv_sec_out       TYPE i,
              lv_total_sec_in  TYPE i,
              lv_total_sec_out TYPE i,
              lv_diff_sec      TYPE i,
              lv_hour_str TYPE string,
              lv_hours TYPE string,
              lv_mins  TYPE n LENGTH 2,
              lv_secs  TYPE n LENGTH 2.

        lv_hour_in = CONV i( lv_debug_gatein(2) ).
        lv_min_in = CONV i( lv_debug_gatein+2(2) ).
        lv_sec_in = CONV i( lv_debug_gatein+4(2) ).

        lv_hour_out = CONV i( lv_debug_gateout(2) ).
        lv_min_out = CONV i( lv_debug_gateout+2(2) ).
        lv_sec_out = CONV i( lv_debug_gateout+4(2) ).

        lv_total_sec_in = ( lv_hour_in * 3600 ) + ( lv_min_in * 60 ) + lv_sec_in.
        lv_total_sec_out = ( lv_hour_out * 3600 ) + ( lv_min_out * 60 ) + lv_sec_out.


DATA(lv_days_diff) = ls_entry-gateoutdate - ls_entry-gateindate.

IF lv_days_diff > 0.
  lv_total_sec_out = lv_total_sec_out + lv_days_diff * 86400.
ENDIF.

IF lv_total_sec_out < lv_total_sec_in.
  lv_total_sec_out = lv_total_sec_out + 86400.
ENDIF.


        lv_diff_sec = lv_total_sec_out - lv_total_sec_in.

        lv_hours = lv_diff_sec DIV 3600.
        lv_mins = ( lv_diff_sec MOD 3600 ) DIV 60.
        lv_secs = lv_diff_sec MOD 60.

IF lv_hours < 10.
  lv_hour_str = |0{ lv_hours }|.
ELSE.
  lv_hour_str = lv_hours.
ENDIF.

*DATA(rv_diff) = |{ lv_hours WIDTH = 2 PAD = '0' }:{ lv_mins WIDTH = 2 PAD = '0' }:{ lv_secs WIDTH = 2 PAD = '0' }|.
data(rv_diff) = |{ lv_hour_str }:{ lv_mins WIDTH = 2 PAD = '0' }:{ lv_secs WIDTH = 2 PAD = '0' }|.
ls_entry-timediffinout = rv_diff.

      ENDIF.

*select from zgateentryheader
*    fields *
*    where gateentryno = '1200000497'
*        into table @data(test).
*
*       loop at test into data(ls_entry).
*        ls_entry-timediffinout = ''.

      MODIFY zgateentryheader FROM @ls_entry.
      ADD 1 TO lv_count.
    ENDLOOP.

    COMMIT WORK.

    out->write( |Successfully updated { lv_count } records.| ).
    out->write( 'Operation completed.' ).
  ENDMETHOD.
ENDCLASS.
