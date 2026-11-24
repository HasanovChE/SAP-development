CLASS z_cl_materials DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS Z_CL_MATERIALS IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    " 1. Define the internal table structure (List of Materials)
    TYPES: BEGIN OF ty_material,
             mat_id   TYPE c LENGTH 10,
             mat_name TYPE string,
             category TYPE string,
             weight   TYPE p LENGTH 8 DECIMALS 2,
           END OF ty_material.

    DATA lt_materials TYPE SORTED TABLE OF ty_material WITH NON-UNIQUE KEY category.


    " 2. Populate the table with 10 rows of data
    lt_materials = VALUE #(
      ( mat_id = 'MAT001' mat_name = 'Steel Beam'     category = 'Heavy'   weight = '150.00' )
      ( mat_id = 'MAT002' mat_name = 'Copper Wire'    category = 'Electric' weight = '12.50' )
      ( mat_id = 'MAT003' mat_name = 'Aluminum Sheet' category = 'Light'   weight = '45.00' )
      ( mat_id = 'MAT004' mat_name = 'Plastic Pipe'   category = 'Plumbing' weight = '8.00' )
      ( mat_id = 'MAT005' mat_name = 'Iron Rod'       category = 'Heavy'   weight = '95.00' )
      ( mat_id = 'MAT006' mat_name = 'Switchboard'    category = 'Electric' weight = '5.20' )
      ( mat_id = 'MAT007' mat_name = 'PVC Connector'  category = 'Plumbing' weight = '1.50' )
      ( mat_id = 'MAT008' mat_name = 'Fiberglass'     category = 'Light'   weight = '22.10' )
      ( mat_id = 'MAT009' mat_name = 'Zinc Plate'     category = 'Light'   weight = '30.00' )
      ( mat_id = 'MAT010' mat_name = 'Brass Valve'    category = 'Plumbing' weight = '14.30' )
    ).

    " 3. User Input simulation
    " Note: ABAP Eclipse Console applications run non-interactively.
    " Change this variable value to test different filters (e.g., 'Heavy', 'Electric', 'Plumbing', 'Light')
    DATA(lv_user_input) = `Plumbing`.

    out->write( |--- Filtering Materials by Category: '{ lv_user_input }' ---| ).

    " 4. Filter and display using modern VALUE with FILTER operator
    DATA(lt_filtered_materials) = FILTER #( lt_materials WHERE category = lv_user_input ).

    " 5. View Data in Console Table Output
    IF lt_filtered_materials IS NOT INITIAL.
      out->write( lt_filtered_materials ).
    ELSE.
      out->write( 'No materials found matching the criteria.' ) .
    ENDIF.

  Endmethod.
ENDCLASS.
