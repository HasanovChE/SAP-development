CLASS zcl_base_asset DEFINITION
  PUBLIC
  " FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES zif_asset_operations.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BASE_ASSET IMPLEMENTATION.


  METHOD zif_asset_operations~insert_data.
*  IMPORTING !iv_data_assets TYPE zassettabletype
*  RAISING  zcx_invalid_status


    LOOP AT !iv_data_assets INTO DATA(data_asset).
      IF data_asset-asset_status = 'A' OR
         data_asset-asset_status = 'N' OR
         data_asset-asset_status = 'U'.

        " Modifies the database table row-by-row using the current row area
        MODIFY zit_assets FROM @data_asset.

        COMMIT WORK.

      ELSE.
        RAISE EXCEPTION TYPE zcx_invalid_status
          EXPORTING
            status_value = data_asset-asset_status.
      ENDIF.
      CONTINUE.
    ENDLOOP.
  ENDMETHOD.


  METHOD zif_asset_operations~update_status.
    SELECT SINGLE asset_id
        FROM zit_assets
        WHERE asset_id = @iv_asset_id
        INTO @DATA(lv_dummy).

    IF sy-subrc = 0.
      " 2. If found
      DATA lv_is_valid TYPE abap_bool.

      CALL FUNCTION 'ZCHECKSTATICDOMAIN'
        EXPORTING
          iv_asset_status = iv_asset_status
        IMPORTING
          res             = lv_is_valid.

      IF lv_is_valid = abap_true.
        UPDATE zit_assets
          SET asset_status = @iv_asset_status
          WHERE asset_id   = @iv_asset_id.
      ELSE.

        RAISE EXCEPTION TYPE zcx_invalid_status
          EXPORTING
            status_value = iv_asset_status.
      ENDIF.
    ELSE.
      " 3. If not found, raise your custom exception
      RAISE EXCEPTION TYPE zcxnotfound
        EXPORTING
          idvalue = iv_asset_id.
    ENDIF.
  ENDMETHOD.


  METHOD zif_asset_operations~update_name.

    " 1. Check if the asset ID exists in the table
    SELECT SINGLE asset_id
      FROM zit_assets
      WHERE asset_id = @iv_asset_id
      INTO @DATA(lv_dummy).

    IF sy-subrc = 0.
      " 2. If found, update the asset name
      UPDATE zit_assets
         SET asset_name = @iv_asset_name
         WHERE asset_id = @iv_asset_id.
    ELSE.
      " 3. If not found, raise your custom exception
      RAISE EXCEPTION TYPE zcxnotfound
        EXPORTING
          idvalue = iv_asset_id.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
