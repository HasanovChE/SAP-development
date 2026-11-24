CLASS zcl_show_airports DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_filter,
             airport_id TYPE char3,
             name       TYPE /dmo/airport_name,
             city       TYPE /dmo/city,
             country    TYPE land1,
           END OF ty_filter.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SHOW_AIRPORTS IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA: ls_filter   TYPE ty_filter,
          lt_airports TYPE STANDARD TABLE OF /dmo/airport,
          airport     LIKE LINE OF lt_airports.

    ls_filter-city = ''.
    ls_filter-country = ''.
    ls_filter-name = ''.
    ls_filter-airport_id = ''.


    DATA(lv_status) = COND string(
     WHEN ls_filter-city       IS NOT INITIAL OR
          ls_filter-country    IS NOT INITIAL OR
          ls_filter-name       IS NOT INITIAL     OR
          ls_filter-airport_id IS NOT INITIAL
     THEN 'FILTER_ACTIVE'
     ELSE 'NO_FILTER'
   ).



    airport = VALUE #( airport_id = 'tes'
    name = 'test'
    city = 'test'
    country = 'tes' ).

    APPEND airport TO lt_airports.

    IF lv_status = 'FILTER_ACTIVE'.
      SELECT *
          FROM /dmo/airport
          WHERE ( airport_id = @ls_filter-airport_id OR @ls_filter-airport_id = @space )
            AND ( name       LIKE @ls_filter-name    OR @ls_filter-name       = @space )
            AND ( city       = @ls_filter-city       OR @ls_filter-city       = @space )
            AND ( country    = @ls_filter-country    OR @ls_filter-country    = @space )
          INTO TABLE @lt_airports.

      airport = VALUE #( airport_id = 'tea'
name = 'tea'
city = 'tea'
country = 'tea' ).

      APPEND airport TO lt_airports.

    ELSE.
      airport = VALUE #( airport_id = 'teb'
name = 'teb'
city = 'teb'
country = 'teb' ).

      APPEND airport TO lt_airports.
      SELECT *
                FROM /dmo/airport
             APPENDING  TABLE @lt_airports.

      APPEND airport TO lt_airports.

    ENDIF.
    LOOP AT lt_airports ASSIGNING FIELD-SYMBOL(<ls_airport>).

      <ls_airport>-country = SWITCH #( <ls_airport>-country
        WHEN 'DE' THEN 'Ger'
        WHEN 'FR' THEN 'Fra'
        WHEN 'AT' THEN 'Aus'
        WHEN 'CH' THEN 'Swi'
        WHEN 'NL' THEN 'Net'
        WHEN 'IT' THEN 'Ita'
        WHEN 'GB' THEN 'Uni'
        WHEN 'ES' THEN 'Spa'
        WHEN 'RU' THEN 'Rus'
        WHEN 'US' THEN 'Uni'
        WHEN 'CA' THEN 'Can'
        WHEN 'MX' THEN 'Mex'
        WHEN 'BR' THEN 'Bra'
        WHEN 'CU' THEN 'Cub'
        WHEN 'AU' THEN 'Aus'
        WHEN 'ZW' THEN 'Zim'
        WHEN 'SA' THEN 'Sou'
        WHEN 'JP' THEN 'Jap'
        WHEN 'SG' THEN 'Sin'
        WHEN 'MY' THEN 'Mal'
        WHEN 'CN' THEN 'Chi'
        WHEN 'TH' THEN 'Tha'
        ELSE <ls_airport>-country " Leaves it as 'DE' / 'US' if not matched
      ).

    ENDLOOP.





    IF sy-subrc = 0.
      out->write( |Total Rows Found: { lines( lt_airports ) }| ).
      out->write( lt_airports ).
    ELSE.
      out->write( 'No airports matched the given filter criteria!' ).
    ENDIF.

  ENDMETHOD.
ENDCLASS.
