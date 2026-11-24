CLASS zfilldata DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZFILLDATA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA lt_eqp TYPE STANDARD TABLE OF zdermm_eqp WITH EMPTY KEY.
    DATA lt_mnt TYPE STANDARD TABLE OF zdermm_mnt WITH EMPTY KEY.
    DATA lv_now TYPE timestampl.

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user)  = cl_abap_context_info=>get_user_technical_name( ).
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    " Clean existing data
    DELETE FROM zdermm_mnt.
    DELETE FROM zdermm_eqp.

    " Equipment (10 records)
    lt_eqp = VALUE #(
      ( equipment_id = 'EQ-0001' equipment_type = 'TANK'
        model = 'T-90M' serial_number = 'SN-T90-0001'
        unit_code = 'UNIT-A1' location = 'Baku Depot'
        status = 'OPERATIONAL' criticality = '1'
        readiness_percentage = 95 )
      ( equipment_id = 'EQ-0002' equipment_type = 'TRUCK'
        model = 'KAMAZ-6560' serial_number = 'SN-KMZ-0002'
        unit_code = 'UNIT-A1' location = 'Baku Depot'
        status = 'OPERATIONAL' criticality = '1'
        readiness_percentage = 90 )
      ( equipment_id = 'EQ-0003' equipment_type = 'HELICOPTER'
        model = 'Mi-17' serial_number = 'SN-MI17-0003'
        unit_code = 'UNIT-B2' location = 'Gabala Base'
        status = 'IN_MAINTENANCE' criticality = '3'
        readiness_percentage = 40 )
      ( equipment_id = 'EQ-0004' equipment_type = 'GENERATOR'
        model = 'CAT-3512' serial_number = 'SN-CAT-0004'
        unit_code = 'UNIT-B2' location = 'Gabala Base'
        status = 'OPERATIONAL' criticality = '2'
        readiness_percentage = 85 )
      ( equipment_id = 'EQ-0005' equipment_type = 'RADAR'
        model = 'RS-12M' serial_number = 'SN-RS-0005'
        unit_code = 'UNIT-C3' location = 'Ganja Station'
        status = 'DOWN' criticality = '3'
        readiness_percentage = 10 )
      ( equipment_id = 'EQ-0006' equipment_type = 'TRUCK'
        model = 'URAL-4320' serial_number = 'SN-URL-0006'
        unit_code = 'UNIT-C3' location = 'Ganja Station'
        status = 'OPERATIONAL' criticality = '2'
        readiness_percentage = 80 )
      ( equipment_id = 'EQ-0007' equipment_type = 'APC'
        model = 'BTR-82A' serial_number = 'SN-BTR-0007'
        unit_code = 'UNIT-D4' location = 'Lankaran Camp'
        status = 'STANDBY' criticality = '2'
        readiness_percentage = 75 )
      ( equipment_id = 'EQ-0008' equipment_type = 'DRONE'
        model = 'Bayraktar TB2' serial_number = 'SN-TB2-0008'
        unit_code = 'UNIT-D4' location = 'Lankaran Camp'
        status = 'OPERATIONAL' criticality = '1'
        readiness_percentage = 98 )
      ( equipment_id = 'EQ-0009' equipment_type = 'GENERATOR'
        model = 'PERKINS-1506' serial_number = 'SN-PRK-0009'
        unit_code = 'UNIT-E5' location = 'Sumqayit Depot'
        status = 'IN_MAINTENANCE' criticality = '2'
        readiness_percentage = 55 )
      ( equipment_id = 'EQ-0010' equipment_type = 'AMBULANCE'
        model = 'GAZ-Sobol' serial_number = 'SN-GAZ-0010'
        unit_code = 'UNIT-E5' location = 'Sumqayit Depot'
        status = 'OPERATIONAL' criticality = '1'
        readiness_percentage = 92 )
    ).

    LOOP AT lt_eqp ASSIGNING FIELD-SYMBOL(<eqp>).
      DATA(lv_idx) = sy-tabix.
      TRY.
          <eqp>-equipment_uuid = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          out->write( 'UUID generation failed' ).
          RETURN.
      ENDTRY.
      <eqp>-last_service_date     = lv_today - ( 20 + lv_idx * 7 ).
      <eqp>-next_service_date     = lv_today + ( 30 + lv_idx * 5 ).
      <eqp>-created_by            = lv_user.
      <eqp>-created_at            = lv_now.
      <eqp>-last_changed_by       = lv_user.
      <eqp>-last_changed_at       = lv_now.
      <eqp>-local_last_changed_at = lv_now.
    ENDLOOP.

    INSERT zdermm_eqp FROM TABLE @lt_eqp.
    out->write( |Equipment inserted: { sy-dbcnt }| ).

    " Maintenance (10 records)
    DATA(lv_yesterday) = cl_abap_tstmp=>add( tstmp = lv_now secs = -86400 ).
    DATA(lv_3days_ago) = cl_abap_tstmp=>add( tstmp = lv_now secs = -259200 ).
    DATA(lv_2h_after)  = cl_abap_tstmp=>add( tstmp = lv_3days_ago secs = 7200 ).
    DATA(lv_5h_after)  = cl_abap_tstmp=>add( tstmp = lv_yesterday secs = 18000 ).

    lt_mnt = VALUE #(
      ( equipment_uuid = lt_eqp[ 1 ]-equipment_uuid
        maintenance_id = 'MN-0001' maintenance_type = 'PREVENTIVE'
        description = 'Scheduled engine oil and filter change'
        status = 'COMPLETED' planned_date = lv_today - 3
        started_at = lv_3days_ago completed_at = lv_2h_after
        technician = 'Rashad Aliyev' )
      ( equipment_uuid = lt_eqp[ 2 ]-equipment_uuid
        maintenance_id = 'MN-0002' maintenance_type = 'INSPECTION'
        description = 'Annual brake system inspection'
        status = 'PLANNED' planned_date = lv_today + 10
        technician = 'Farid Mammadov' )
      ( equipment_uuid = lt_eqp[ 3 ]-equipment_uuid
        maintenance_id = 'MN-0003' maintenance_type = 'CORRECTIVE'
        description = 'Main rotor gearbox vibration repair'
        status = 'IN_PROGRESS' planned_date = lv_today - 1
        started_at = lv_yesterday
        technician = 'Elchin Hasanov' )
      ( equipment_uuid = lt_eqp[ 4 ]-equipment_uuid
        maintenance_id = 'MN-0004' maintenance_type = 'PREVENTIVE'
        description = 'Coolant system flush and belt check'
        status = 'PLANNED' planned_date = lv_today + 15
        technician = 'Nigar Guliyeva' )
      ( equipment_uuid = lt_eqp[ 5 ]-equipment_uuid
        maintenance_id = 'MN-0005' maintenance_type = 'CORRECTIVE'
        description = 'Antenna drive motor replacement'
        status = 'PLANNED' planned_date = lv_today + 2
        technician = 'Tural Ismayilov' )
      ( equipment_uuid = lt_eqp[ 6 ]-equipment_uuid
        maintenance_id = 'MN-0006' maintenance_type = 'PREVENTIVE'
        description = 'Transmission fluid replacement'
        status = 'COMPLETED' planned_date = lv_today - 3
        started_at = lv_3days_ago completed_at = lv_2h_after
        technician = 'Rashad Aliyev' )
      ( equipment_uuid = lt_eqp[ 7 ]-equipment_uuid
        maintenance_id = 'MN-0007' maintenance_type = 'INSPECTION'
        description = 'Armor and suspension inspection'
        status = 'PLANNED' planned_date = lv_today + 20
        technician = 'Samir Abdullayev' )
      ( equipment_uuid = lt_eqp[ 8 ]-equipment_uuid
        maintenance_id = 'MN-0008' maintenance_type = 'PREVENTIVE'
        description = 'Firmware update and sensor calibration'
        status = 'COMPLETED' planned_date = lv_today - 1
        started_at = lv_yesterday completed_at = lv_5h_after
        technician = 'Aysel Karimova' )
      ( equipment_uuid = lt_eqp[ 9 ]-equipment_uuid
        maintenance_id = 'MN-0009' maintenance_type = 'CORRECTIVE'
        description = 'Fuel injector pump replacement'
        status = 'IN_PROGRESS' planned_date = lv_today
        started_at = lv_now
        technician = 'Elchin Hasanov' )
      ( equipment_uuid = lt_eqp[ 10 ]-equipment_uuid
        maintenance_id = 'MN-0010' maintenance_type = 'PREVENTIVE'
        description = 'Medical equipment power supply check'
        status = 'PLANNED' planned_date = lv_today + 7
        technician = 'Nigar Guliyeva' )
    ).

    LOOP AT lt_mnt ASSIGNING FIELD-SYMBOL(<mnt>).
      TRY.
          <mnt>-maintenance_uuid = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          out->write( 'UUID generation failed' ).
          RETURN.
      ENDTRY.
      <mnt>-created_by                  = lv_user.
      <mnt>-created_at                  = lv_now.
      <mnt>-last_changed_by             = lv_user.
      <mnt>-last_changed_at             = lv_now.
      <mnt>-maint_local_last_changed_at = lv_now.
    ENDLOOP.

    INSERT zdermm_mnt FROM TABLE @lt_mnt.
    out->write( |Maintenance inserted: { sy-dbcnt }| ).

    COMMIT WORK.

  ENDMETHOD.
ENDCLASS.
