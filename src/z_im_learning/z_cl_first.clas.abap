CLASS z_cl_first DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    " 1. UNDERSTANDING THE BASICS OF ABAP
    METHODS constructor.

    " 2. WORKING WITH BASIC DATA OBJECTS AND DATA TYPES
    METHODS demo_data_objects.

    " 3. PROCESSING DATA
    METHODS demo_data_processing.

    " 4. USING CONTROL STRUCTURES IN ABAP
    METHODS demo_control_structures.

    " 5. WORKING WITH SIMPLE INTERNAL TABLES
    METHODS demo_internal_tables.

    " 6. EXECUTE
    METHODS execute_app.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA printt TYPE REF TO if_oo_adt_classrun_out.

    TYPES: BEGIN OF ty_student,
             id   TYPE i,
             name TYPE string,
             age  TYPE i,
           END OF ty_student.

    DATA: mt_students TYPE STANDARD TABLE OF ty_student,
          ms_student  TYPE ty_student.
ENDCLASS.



CLASS Z_CL_FIRST IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    me->printt = out.
    me->execute_app( ).

  ENDMETHOD.


  METHOD constructor.
  ENDMETHOD.


  METHOD demo_data_objects.
    DATA: lv_integer TYPE i,
          lv_char    TYPE c LENGTH 10,
          lv_string  TYPE string,
          lv_packed  TYPE p DECIMALS 2.

    CONSTANTS: lc_company TYPE string VALUE 'SAP SE'.

    lv_integer = 100.
    lv_char    = 'Developer'.
    lv_string  = 'SAP ABAP!'.
    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
    lv_packed  = '1550.75'.

    printt->write( lv_integer ).
    printt->write( lv_char ).
    printt->write( lv_string ).
    printt->write( lv_date ).
    printt->write( lv_packed ).
    printt->write( lc_company ).
  ENDMETHOD.


  METHOD demo_data_processing.
    DATA: lv_num1   TYPE i VALUE 50,
          lv_num2   TYPE i VALUE 20,
          lv_result TYPE i,
          lv_text1  TYPE string VALUE 'SAP',
          lv_text2  TYPE string VALUE 'ABAP',
          lv_joined TYPE string.

    lv_result = lv_num1 + lv_num2.
    printt->write( lv_result ).
    lv_joined = lv_text1 && ` ` && lv_text2.
    printt->write( lv_joined ).
  ENDMETHOD.


  METHOD demo_control_structures.
    DATA: lv_score TYPE i VALUE 85.

    IF lv_score >= 90.
      printt->write( 'Best!' ).
    ELSEIF lv_score >= 70.
      printt->write( 'Good!' ).
    ELSE.
      printt->write( 'Bad!' ).
    ENDIF.

    DO 3 TIMES.
      DATA(lv_index) = sy-index.
      printt->write( lv_index ).
    ENDDO.
  ENDMETHOD.


  METHOD demo_internal_tables.
    CLEAR mt_students.

    ms_student-id   = 1.
    ms_student-name = 'Ali Mammadov'.
    ms_student-age  = 21.
    APPEND ms_student TO mt_students.

    ms_student-id   = 2.
    ms_student-name = 'Aytan Aliyeva'.
    ms_student-age  = 19.
    APPEND ms_student TO mt_students.

    LOOP AT mt_students INTO ms_student.
      printt->write( ms_student-id ).
      printt->write( ms_student-name ).
      printt->write( ms_student-age ).
    ENDLOOP.

    IF line_exists( mt_students[ id = 2 ] ).
      DATA(ls_found) = mt_students[ id = 2 ].
      printt->write( ls_found-name ).
    ENDIF.
  ENDMETHOD.


  METHOD execute_app.
    me->demo_data_objects( ).
    me->demo_data_processing( ).
    me->demo_control_structures( ).
    me->demo_internal_tables( ).
  ENDMETHOD.
ENDCLASS.
