 CLASS z_cl_countrieslist DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS Z_CL_COUNTRIESLIST IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    " 1. MAKE: Define the structure using fixed-length character types
    TYPES: BEGIN OF ty_country,
             client       TYPE c LENGTH 3,
             language     TYPE c LENGTH 1,
             country_code TYPE c LENGTH 3,
             name         TYPE c LENGTH 50,
             nationality  TYPE c LENGTH 50,
             long_name    TYPE c LENGTH 50,
           END OF ty_country.

    DATA lt_country_table TYPE STANDARD TABLE OF ty_country WITH EMPTY KEY.

    " 2. FILL: Populate the table with exact fixed-length records
    lt_country_table = VALUE #(
      ( client = '800' language = 'E' country_code = 'GA' name = 'Gabon'          nationality = ''            long_name = 'Gabon' )
      ( client = '800' language = 'E' country_code = 'GB' name = 'Great Britain'  nationality = 'British'     long_name = 'Great Britain' )
      ( client = '800' language = 'E' country_code = 'GD' name = 'Grenada'        nationality = ''            long_name = 'Grenada' )
      ( client = '800' language = 'E' country_code = 'GE' name = 'Georgia'        nationality = ''            long_name = 'Georgia' )
      ( client = '800' language = 'E' country_code = 'GL' name = 'Greenland'      nationality = 'Greenlander' long_name = 'Greenland' )
    ).

     APPEND LINES OF lt_country_table TO lt_country_table.

*      APPEND VALUE #(
*      ( client = '800' language = 'E' country_code = 'GA' name = 'Gabon'          nationality = ''            long_name = 'Gabon' )
*      ( client = '800' language = 'E' country_code = 'GB' name = 'Great Britain'  nationality = 'British'     long_name = 'Great Britain' )
*      ( client = '800' language = 'E' country_code = 'GD' name = 'Grenada'        nationality = ''            long_name = 'Grenada' )
*      ( client = '800' language = 'E' country_code = 'GE' name = 'Georgia'        nationality = ''            long_name = 'Georgia' )
*      ( client = '800' language = 'E' country_code = 'GL' name = 'Greenland'      nationality = 'Greenlander' long_name = 'Greenland' )
*    ) TO lt_country_table.

    " 3. SELECT: Now perfectly valid because nationality is a flat CHAR type
    SELECT *
      FROM @lt_country_table AS mock_db
      WHERE nationality <> ''
      INTO TABLE @DATA(lt_filtered_countries).

    " 4. OUTPUT
    out->write( '--- Selected Countries ---' ).
    out->write( lt_filtered_countries ).

  ENDMETHOD.
ENDCLASS.
