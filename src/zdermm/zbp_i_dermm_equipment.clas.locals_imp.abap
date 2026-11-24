CLASS lhc_Equipment DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES: BEGIN OF ty_eqp_row,
             equipment_id      TYPE string, equipment_type TYPE string, model TYPE string,
             serial_number     TYPE string, unit_code TYPE string, location TYPE string,
             status            TYPE string, criticality TYPE string, readiness TYPE string,
             last_service_date TYPE string, next_service_date TYPE string,
           END OF ty_eqp_row,

           BEGIN OF ty_mnt_row,
             maintenance_id   TYPE string,
             equipment_id     TYPE string,
             maintenance_type TYPE string,
             description      TYPE string,
             status           TYPE string,
             planned_date     TYPE string,
             started_at       TYPE string,
             technician       TYPE string,
           END OF ty_mnt_row.

    METHODS uploadFile FOR MODIFY
      IMPORTING keys FOR ACTION Equipment~uploadFile.

    METHODS read_sheet IMPORTING iv_xlsx TYPE xstring iv_pos TYPE i
                       CHANGING  ct_rows TYPE STANDARD TABLE.
    METHODS to_date    IMPORTING iv_str TYPE string RETURNING VALUE(rv_date) TYPE d.
    METHODS to_tstmpl IMPORTING iv_str TYPE string RETURNING VALUE(rv_ts) TYPE timestampl.

    METHODS get_instance_features FOR INSTANCE FEATURES
      keys REQUEST requested_features FOR Equipment RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR Equipment RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR Equipment RESULT result.

    METHODS CompleteMaintenance FOR MODIFY
       keys FOR ACTION Equipment~CompleteMaintenance RESULT result.

    METHODS MarkReady FOR MODIFY
       keys FOR ACTION Equipment~MarkReady RESULT result.

    METHODS StartMaintenance FOR MODIFY
       keys FOR ACTION Equipment~StartMaintenance RESULT result.

    METHODS CalculateReadiness FOR DETERMINE ON MODIFY
       keys FOR Equipment~CalculateReadiness.

    METHODS SetDefaults FOR DETERMINE ON MODIFY
       keys FOR Equipment~SetDefaults.

    METHODS ValidateEquipment FOR VALIDATE ON SAVE
       keys FOR Equipment~ValidateEquipment.

ENDCLASS.

CLASS lhc_Equipment IMPLEMENTATION.

  METHOD to_tstmpl.
    DATA(lv) = condense( iv_str ).
    IF lv IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_date) = to_date( lv ).
    IF lv_date IS INITIAL.
      RETURN.
    ENDIF.

    CONVERT DATE lv_date TIME '000000' INTO TIME STAMP rv_ts TIME ZONE 'UTC'.

    IF matches( val = lv regex = '\d{1,6}\.\d+' ).
      DATA lv_dec TYPE p LENGTH 16 DECIMALS 7.
      lv_dec = lv.
      DATA(lv_secs) = CONV i( round( val = ( lv_dec - floor( lv_dec ) ) * 86400 dec = 0 ) ).
      rv_ts = cl_abap_tstmp=>add( tstmp = rv_ts secs = lv_secs ).
    ENDIF.
  ENDMETHOD.

  METHOD read_sheet.
    DATA(lo_ws) = xco_cp_xlsx=>document->for_file_content( iv_xlsx )->read_access(
                    )->get_workbook( )->worksheet->at_position( iv_pos ).
    DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->from_row(
                         xco_cp_xlsx=>coordinate->for_numeric_value( 2 ) )->get_pattern( ).
    lo_ws->select( lo_pattern )->row_stream( )->operation->write_to( REF #( ct_rows )
      )->set_value_transformation( xco_cp_xlsx_read_access=>value_transformation->string_value
      )->execute( ).
  ENDMETHOD.

  METHOD to_date.
    DATA(lv) = condense( iv_str ).
    IF lv IS INITIAL.
      RETURN.
    ENDIF.

    IF matches( val = lv regex = '\d{1,6}(\.\d+)?' ).
      DATA(lv_int) = lv.
      SPLIT lv AT '.' INTO lv_int DATA(lv_dummy).
      rv_date = CONV d( '18991230' ) + CONV i( lv_int ).
      RETURN.
    ENDIF.

    IF matches( val = lv regex = '\d{2}\.\d{2}\.\d{4}' ).
      rv_date = |{ lv+6(4) }{ lv+3(2) }{ lv(2) }|.
      RETURN.
    ENDIF.

    lv = replace( val = lv sub = '-' with = '' occ = 0 ).
    IF strlen( lv ) >= 8 AND lv(8) CO '0123456789'.
      rv_date = lv(8).
    ENDIF.
  ENDMETHOD.

  METHOD uploadFile.
    DATA lv_now TYPE timestampl.
    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    TRY.
        DATA: lt_eqp        TYPE STANDARD TABLE OF ty_eqp_row,
              lt_mnt        TYPE STANDARD TABLE OF ty_mnt_row,
              lt_eqp_create TYPE TABLE FOR CREATE zi_dermm_equipment,
              lt_mnt_create TYPE TABLE FOR CREATE zi_dermm_equipment\_Maintenance.

*lt_mnt_create is an internal table variable in SAP ABAP RAP (RESTful Application Programming)
*used to store data for creating new records in the _Maintenance child entity under the zi_dermm_equipment root entity.
*Here is the quick breakdown:
*• TYPE TABLE FOR CREATE: This tells the system that the internal table is specially structured to hold data meant for a create operation (rather than deep updates or deletes).
*• zi_dermm_equipment\_Maintenance: This targets the child entity. zi_dermm_equipment is your root/parent business object (e.g., Equipment),
*and \_Maintenance is its associated child composition (e.g., Maintenance Logs).
*In practice, you fill this table with your new maintenance records and pass it to a MODIFY ENTITIES statement to execute the creation in the database.

        DATA(lv_file) = keys[ 1 ]-%param-_streamproperties-filecontent.
* It is used to read the raw binary data (XSTRING) of a file uploaded by the user (e.g., Excel, PDF, or an image) and assign it to a variable named `lv_file`.

        IF lv_file IS INITIAL.
          APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                           text = 'No file choosen' ) ) TO reported-equipment.
          RETURN.
        ENDIF.

        read_sheet( EXPORTING iv_xlsx = lv_file iv_pos = 1 CHANGING ct_rows = lt_eqp ).
        read_sheet( EXPORTING iv_xlsx = lv_file iv_pos = 2 CHANGING ct_rows = lt_mnt ).
*These lines of code parse the different sheets of the Excel file (XLSX)—
*which you read into the `lv_file` variable in the previous step—and populate the corresponding internal tables.

        " --- Equipment ---
        LOOP AT lt_eqp ASSIGNING FIELD-SYMBOL(<e>) WHERE equipment_id IS NOT INITIAL.
          APPEND VALUE #(
            %cid                 = |EQ_{ <e>-equipment_id }|
            %is_draft            = if_abap_behv=>mk-off
            EquipmentId          = <e>-equipment_id
            EquipmentType        = <e>-equipment_type
            Model                = <e>-model
            SerialNumber         = <e>-serial_number
            UnitCode             = <e>-unit_code
            Location             = <e>-location
            Status               = <e>-status
            Criticality          = <e>-criticality
            ReadinessPercentage  = CONV #( <e>-readiness )
            LastServiceDate      = to_date( <e>-last_service_date )
            NextServiceDate      = to_date( <e>-next_service_date )
            CreatedBy          = lv_user
CreatedAt          = lv_now
LastChangedBy      = lv_user
LastChangedAt      = lv_now
LocalLastChangedAt = lv_now
            %control = VALUE #( EquipmentId = if_abap_behv=>mk-on EquipmentType = if_abap_behv=>mk-on
              Model = if_abap_behv=>mk-on SerialNumber = if_abap_behv=>mk-on UnitCode = if_abap_behv=>mk-on
              Location = if_abap_behv=>mk-on Status = if_abap_behv=>mk-on Criticality = if_abap_behv=>mk-on
              ReadinessPercentage = if_abap_behv=>mk-on LastServiceDate = if_abap_behv=>mk-on
              NextServiceDate = if_abap_behv=>mk-on CreatedBy = if_abap_behv=>mk-on  CreatedAt = if_abap_behv=>mk-on
LastChangedBy = if_abap_behv=>mk-on  LastChangedAt = if_abap_behv=>mk-on
LocalLastChangedAt = if_abap_behv=>mk-on ) ) TO lt_eqp_create .


*This code populates the `%control` structure for a new equipment record being added to the `lt_eqp_create` table,
*informing the system which fields (e.g., ID, Model, Status, etc.) are to be updated or created.
*By using the value `if_abap_behv=>mk-on`, all these specified fields are activated (an "active" flag is set),
*ensuring that the RAP processing logic includes them—rather than leaving them blank—when writing to the database.

        ENDLOOP.

        LOOP AT lt_mnt ASSIGNING FIELD-SYMBOL(<m>) WHERE equipment_id IS NOT INITIAL.

          IF NOT line_exists( lt_eqp[ equipment_id = <m>-equipment_id ] ).
            APPEND VALUE #( %msg = new_message_with_text(
                severity = if_abap_behv_message=>severity-error
                text     = |Maintenance { <m>-maintenance_id }: Equipment '{ <m>-equipment_id }' 1-ci sheet-də tapılmadı| )
              ) TO reported-equipment.
            CONTINUE.
          ENDIF.
          APPEND VALUE #(
            %cid_ref = |EQ_{ <m>-equipment_id }|
            %is_draft = if_abap_behv=>mk-off
            %target = VALUE #( ( %cid = |MN_{ <m>-equipment_id }_{ <m>-maintenance_id }|
                %is_draft       = if_abap_behv=>mk-off
                MaintenanceId   = <m>-maintenance_id
                MaintenanceType = <m>-maintenance_type
                Description     = <m>-description
                Status          = <m>-status
                PlannedDate     = to_date( <m>-planned_date )
                StartedAt = to_tstmpl( <m>-started_at )
                Technician      = <m>-technician
                CreatedBy              = lv_user
CreatedAt              = lv_now
LastChangedBy          = lv_user
LastChangedAt          = lv_now
MaintLocalLastChangedAt = lv_now
                %control = VALUE #( MaintenanceId = if_abap_behv=>mk-on MaintenanceType = if_abap_behv=>mk-on
                  Description = if_abap_behv=>mk-on Status = if_abap_behv=>mk-on
                  PlannedDate = if_abap_behv=>mk-on StartedAt = if_abap_behv=>mk-on Technician = if_abap_behv=>mk-on CreatedBy = if_abap_behv=>mk-on CreatedAt = if_abap_behv=>mk-on
LastChangedBy = if_abap_behv=>mk-on LastChangedAt = if_abap_behv=>mk-on
MaintLocalLastChangedAt = if_abap_behv=>mk-on ) ) ) ) TO lt_mnt_create.
        ENDLOOP.

        MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
          ENTITY Equipment CREATE FROM lt_eqp_create
          ENTITY Equipment CREATE BY \_Maintenance FROM lt_mnt_create
          MAPPED DATA(mapped_eml)
          FAILED DATA(failed_eml)
          REPORTED DATA(reported_eml).

        mapped-equipment = CORRESPONDING #( mapped_eml-equipment ).
        failed-equipment = CORRESPONDING #( failed_eml-equipment ).
        reported-equipment = CORRESPONDING #( reported_eml-equipment ).
        mapped-maintenance   = CORRESPONDING #( mapped_eml-maintenance ).
        failed-maintenance   = CORRESPONDING #( failed_eml-maintenance ).
        reported-maintenance = CORRESPONDING #( reported_eml-maintenance ).

        DATA(lv_eqp_cnt) = lines( mapped-equipment ).
        DATA(lv_mnt_cnt) = lines( mapped-maintenance ).

        IF lines( failed-equipment ) = 0 AND lines( failed-maintenance ) = 0.
          APPEND VALUE #( %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-success
              text     = |Upload successful: { lv_eqp_cnt } equipment and { lv_mnt_cnt } maintenance records created| )
            ) TO reported-equipment.
        ELSE.
          APPEND VALUE #( %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text     = |Upload finished with errors: { lines( failed_eml-equipment ) } equipment and { lines( failed_eml-maintenance ) } maintenance records failed| )
            ) TO reported-equipment.
        ENDIF.


     CATCH cx_root INTO DATA(lx).
        APPEND VALUE #(
          %msg = new_message_with_text(
                    severity = if_abap_behv_message=>severity-error
                   text     = |Upload xətası: { lx->get_text( ) } ({ cl_abap_classdescr=>get_class_name( lx ) })| )
        ) TO reported-equipment.



    ENDTRY.
  ENDMETHOD.

  METHOD get_instance_features.
*  READ ENTITIES OF ZI_DERMM_EQUIPMENT IN LOCAL MODE
*    ENTITY Equipment
*    FIELDS ( UnitCode Status )
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_equipment).
*
*  LOOP AT lt_equipment INTO DATA(ls_equipment).
*
*    AUTHORITY-CHECK OBJECT 'ZDERMM_EQP'
*      ID 'UNIT' FIELD ls_equipment-UnitCode
*      ID 'ACTVT' FIELD '02'.
*
*    IF sy-subrc <> 0.
*
*      APPEND VALUE #(
*        %tky = ls_equipment-%tky
*        %update = if_abap_behv=>auth-allowed
*        %delete = if_abap_behv=>auth-allowed
*      ) TO result.
*
*    ENDIF.
*
*  ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
*  IF requested_authorizations-%create = if_abap_behv=>mk-on.
*      result-%create = if_abap_behv=>auth-allowed.
*    ENDIF.
  ENDMETHOD.

  METHOD CompleteMaintenance.
    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Equipment
      FIELDS ( Status )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_equipment).

    LOOP AT lt_equipment INTO DATA(ls_equipment).

      IF ls_equipment-Status <> 'MAINTENANCE'.

        APPEND VALUE #(
          %tky = ls_equipment-%tky

          %msg = new_message(
            id       = 'ZDERMM'
            number   = '005'
            severity = if_abap_behv_message=>severity-error
            v1       = 'Equipment is not under maintenance'
          )
        ) TO reported-equipment.

        CONTINUE.

      ENDIF.

      MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
        ENTITY Equipment
        UPDATE FIELDS (
          Status
          ReadinessPercentage
          LastServiceDate
        )
        WITH VALUE #(
          (
            %tky = ls_equipment-%tky
            Status = 'AVAILABLE'
            ReadinessPercentage = 100
            LastServiceDate = cl_abap_context_info=>get_system_date( )
          )
        ).

    ENDLOOP.

  ENDMETHOD.

  METHOD MarkReady.
    MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
        ENTITY Equipment
        UPDATE FIELDS (
          Status
          ReadinessPercentage
        )
        WITH VALUE #(
          FOR key IN keys
          (
            %tky = key-%tky
            Status = 'AVAILABLE'
            ReadinessPercentage = 100
          )
        ).

  ENDMETHOD.

  METHOD StartMaintenance.
    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
        ENTITY Equipment
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_equipment).

    LOOP AT lt_equipment INTO DATA(ls_equipment).

      IF ls_equipment-Status <> 'AVAILABLE'.

        APPEND VALUE #(
          %tky = ls_equipment-%tky

          %msg = new_message(
            id       = 'ZDERMM'
            number   = '004'
            severity = if_abap_behv_message=>severity-error
            v1       = 'Equipment is not available'
          )
        ) TO reported-equipment.

        CONTINUE.

      ENDIF.

      MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
        ENTITY Equipment
        UPDATE FIELDS ( Status )
        WITH VALUE #(
          (
            %tky = ls_equipment-%tky
            Status = 'MAINTENANCE'
          )
        ).

    ENDLOOP.

    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Equipment
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #(
      FOR ls_result IN lt_result
      (
        %tky = ls_result-%tky
        %param = ls_result
      )
    ).
  ENDMETHOD.

  METHOD CalculateReadiness.
    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
        ENTITY Equipment
        FIELDS ( Criticality )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_equipment).

    MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Equipment
      UPDATE FIELDS ( ReadinessPercentage )
      WITH VALUE #(
        FOR equipment IN lt_equipment
        (
          %tky = equipment-%tky

          ReadinessPercentage =
            SWITCH #( equipment-Criticality
              WHEN '1' THEN 100
              WHEN '2' THEN 95
              WHEN '3' THEN 90
              WHEN '4' THEN 80
              ELSE 0 )
        )
      ).
  ENDMETHOD.

  METHOD SetDefaults.
    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Equipment
      FIELDS ( EquipmentID Status ReadinessPercentage )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_equipment).

    DATA lt_update TYPE TABLE FOR UPDATE zi_dermm_equipment\\Equipment.

    LOOP AT lt_equipment INTO DATA(ls_eq).
      TRY.
          DATA(lv_uuid) = cl_system_uuid=>create_uuid_c32_static( ).
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.

      APPEND VALUE #(
        %tky = ls_eq-%tky
        EquipmentID = COND #( WHEN ls_eq-EquipmentID IS INITIAL
                              THEN |EQ-{ lv_uuid(8) }|
                              ELSE ls_eq-EquipmentID )
        Status = COND #( WHEN ls_eq-Status IS INITIAL
                         THEN 'AVAILABLE' ELSE ls_eq-Status )
        ReadinessPercentage = COND #( WHEN ls_eq-ReadinessPercentage IS INITIAL
                                      THEN 100 ELSE ls_eq-ReadinessPercentage )
      ) TO lt_update.
    ENDLOOP.

    MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Equipment
      UPDATE FIELDS ( EquipmentID Status ReadinessPercentage )
      WITH lt_update.
  ENDMETHOD.


  METHOD ValidateEquipment.
    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
        ENTITY Equipment
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_equipment).

    LOOP AT lt_equipment INTO DATA(ls_equipment).

      IF ls_equipment-SerialNumber IS INITIAL.

        APPEND VALUE #(
          %tky = ls_equipment-%tky

          %msg = new_message(
            id       = 'ZDERMM'
            number   = '001'
            severity = if_abap_behv_message=>severity-error
            v1       = 'Serial number is mandatory'
          )

          %element-SerialNumber = if_abap_behv=>mk-on
        ) TO reported-equipment.

        APPEND VALUE #( %tky = ls_equipment-%tky )
          TO failed-equipment.

      ENDIF.


      IF ls_equipment-Criticality NOT BETWEEN '1' AND '4'.

        APPEND VALUE #(
          %tky = ls_equipment-%tky

          %msg = new_message(
            id       = 'ZDERMM'
            number   = '002'
            severity = if_abap_behv_message=>severity-error
            v1       = 'Criticality must be between 1 and 4'
          )

          %element-Criticality = if_abap_behv=>mk-on
        ) TO reported-equipment.

        APPEND VALUE #( %tky = ls_equipment-%tky )
          TO failed-equipment.

      ENDIF.


      IF ls_equipment-NextServiceDate IS NOT INITIAL
         AND ls_equipment-LastServiceDate IS NOT INITIAL
         AND ls_equipment-NextServiceDate <
             ls_equipment-LastServiceDate.

        APPEND VALUE #(
          %tky = ls_equipment-%tky

          %msg = new_message(
            id       = 'ZDERMM'
            number   = '003'
            severity = if_abap_behv_message=>severity-error
            v1       = 'Next service date cannot be before last service date'
          )

          %element-NextServiceDate = if_abap_behv=>mk-on
        ) TO reported-equipment.

        APPEND VALUE #( %tky = ls_equipment-%tky )
          TO failed-equipment.

      ENDIF.

      " ValidateEquipment
      IF ls_equipment-ReadinessPercentage > 100.
        APPEND VALUE #( %tky = ls_equipment-%tky ) TO failed-equipment.
        APPEND VALUE #( %tky = ls_equipment-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Readiness must be between 0 and 100' )
                        %element-ReadinessPercentage = if_abap_behv=>mk-on ) TO reported-equipment.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_Maintenance DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR Maintenance RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR Maintenance RESULT result.

    METHODS Complete FOR MODIFY
       keys FOR ACTION Maintenance~Complete RESULT result.

    METHODS Start FOR MODIFY
       keys FOR ACTION Maintenance~Start RESULT result.

    METHODS ValidateMaintenance FOR VALIDATE ON SAVE
       keys FOR Maintenance~ValidateMaintenance.

    METHODS SetMaintDefaults FOR DETERMINE ON MODIFY
       keys FOR Maintenance~SetMaintDefaults.
    METHODS SetStatusTimes FOR DETERMINE ON MODIFY
       keys FOR Maintenance~SetStatusTimes.
ENDCLASS.

CLASS lhc_Maintenance IMPLEMENTATION.
  METHOD SetStatusTimes.
    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance
      FIELDS ( Status StartedAt CompletedAt )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_maint).

    DATA lv_now TYPE timestampl.
    GET TIME STAMP FIELD lv_now.

    DATA lt_update TYPE TABLE FOR UPDATE zi_dermm_equipment\\Maintenance.

    LOOP AT lt_maint INTO DATA(ls_m).
      DATA ls_upd LIKE LINE OF lt_update.
      CLEAR ls_upd.
      ls_upd-%tky = ls_m-%tky.
      CASE ls_m-Status.
        WHEN 'INPROGRESS'.
          IF ls_m-StartedAt IS INITIAL.
            ls_upd-StartedAt = lv_now.
          ENDIF.
          ls_upd-CompletedAt = 0.
        WHEN 'COMPLETED'.
          IF ls_m-StartedAt IS INITIAL.
            ls_upd-StartedAt = lv_now.
          ENDIF.
          IF ls_m-CompletedAt IS INITIAL.
            ls_upd-CompletedAt = lv_now.
          ENDIF.
        WHEN 'PLANNED'.
          ls_upd-StartedAt   = 0.
          ls_upd-CompletedAt = 0.
      ENDCASE.
      APPEND ls_upd TO lt_update.
    ENDLOOP.

    MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance
      UPDATE FIELDS ( StartedAt CompletedAt )
      WITH lt_update.
  ENDMETHOD.

  METHOD Start.
    MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance
      UPDATE FIELDS ( Status )
      WITH VALUE #( FOR key IN keys ( %tky = key-%tky Status = 'INPROGRESS' ) ).

    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance ALL FIELDS
      WITH CORRESPONDING #( keys ) RESULT DATA(lt_result).
    result = VALUE #( FOR r IN lt_result ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD Complete.
    MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance
      UPDATE FIELDS ( Status )
      WITH VALUE #( FOR key IN keys ( %tky = key-%tky Status = 'COMPLETED' ) ).

    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance ALL FIELDS
      WITH CORRESPONDING #( keys ) RESULT DATA(lt_result).
    result = VALUE #( FOR r IN lt_result ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.




  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD ValidateMaintenance.
  ENDMETHOD.

  METHOD SetMaintDefaults.
    READ ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance
      FIELDS ( MaintenanceID Status )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_maint).

    DATA lt_update TYPE TABLE FOR UPDATE zi_dermm_equipment\\Maintenance.

    LOOP AT lt_maint INTO DATA(ls_m).
      TRY.
          DATA(lv_uuid) = cl_system_uuid=>create_uuid_c32_static( ).
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.

      APPEND VALUE #(
        %tky = ls_m-%tky
        MaintenanceID = COND #( WHEN ls_m-MaintenanceID IS INITIAL
                                THEN |MN-{ lv_uuid(8) }|
                                ELSE ls_m-MaintenanceID )
        Status = COND #( WHEN ls_m-Status IS INITIAL
                         THEN 'PLANNED' ELSE ls_m-Status )
      ) TO lt_update.
    ENDLOOP.

    MODIFY ENTITIES OF zi_dermm_equipment IN LOCAL MODE
      ENTITY Maintenance
      UPDATE FIELDS ( MaintenanceID Status )
      WITH lt_update.
  ENDMETHOD.

ENDCLASS.
