CLASS zcl_test_crud DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.



CLASS ZCL_TEST_CRUD IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    " 1. CREATE 10 USERS
    MODIFY ENTITIES OF zi_user_management
      ENTITY User
      CREATE FIELDS ( Firstname Lastname Age Salary Active Role )
      WITH VALUE #(
        ( %cid = 'CID_1'  Firstname = ''     Lastname = 'Doe'      Age = 300 Salary = 5000 Active = abap_true  Role = 'Developer' )
        ( %cid = 'CID_2'  Firstname = ''    Lastname = 'Smith'    Age = 250 Salary = 4500 Active = abap_true  Role = 'Tester' )
        ( %cid = 'CID_3'  Firstname = ''      Lastname = 'Johnson'  Age = 400 Salary = 7000 Active = abap_true  Role = 'Architect' )
        ( %cid = 'CID_4'  Firstname = 'Emma'     Lastname = 'Brown'    Age = 28 Salary = 4800 Active = abap_true  Role = 'Designer' )
        ( %cid = 'CID_5'  Firstname = 'Michael'  Lastname = 'Davis'    Age = 35 Salary = 6200 Active = abap_false Role = 'Manager' )
        ( %cid = 'CID_6'  Firstname = 'Sarah'    Lastname = 'Wilson'   Age = 22 Salary = 3500 Active = abap_true  Role = 'Junior' )
        ( %cid = 'CID_7'  Firstname = 'David'    Lastname = 'Taylor'   Age = 45 Salary = 8000 Active = abap_true  Role = 'Director' )
        ( %cid = 'CID_8'  Firstname = 'Olivia'   Lastname = 'Anderson' Age = 29 Salary = 5200 Active = abap_true  Role = 'Developer' )
        ( %cid = 'CID_9'  Firstname = 'James'    Lastname = 'Thomas'   Age = 33 Salary = 5800 Active = abap_false Role = 'Analyst' )
        ( %cid = 'CID_10' Firstname = 'Sophia'   Lastname = 'White'    Age = 26 Salary = 4200 Active = abap_true  Role = 'QA' )
      )
      MAPPED DATA(mapped_data)
      FAILED DATA(failed_data)
      REPORTED DATA(reported_data).



    " Save to DB Table
    COMMIT ENTITIES.
IF failed_data IS INITIAL AND  reported_data IS INITIAL.
  out->write( 'New data added' ).
ELSE.
  out->write( 'Error occurred during save' ).
ENDIF..

    " Print created User IDs
    LOOP AT mapped_data-user ASSIGNING FIELD-SYMBOL(<user>).
      out->write( |Created User ID: { <user>-Id }| ).
    ENDLOOP.

    " Get the newly generated ID
    DATA(lv_new_id) = mapped_data-user[ 1 ]-Id.
    out->write( |Created User with ID: { lv_new_id }| ).

    " 2. READ ALL CREATED USERS FROM VIEW
    READ ENTITIES OF zi_user_management
      ENTITY User
      ALL FIELDS WITH VALUE #( FOR <m> IN mapped_data-user ( Id = <m>-Id ) )
      RESULT DATA(read_result).

    out->write( '--- Users ---' ).
    out->write( read_result ).

    " 3. UPDATE USER
    " Example: Update Salary to 6000
    MODIFY ENTITIES OF zi_user_management
      ENTITY User
      UPDATE FIELDS ( Salary )
      WITH VALUE #( ( Id = lv_new_id Salary = 6000 ) ).

    COMMIT ENTITIES.
    out->write( '--- User Updated ---' ).

    " 4. DELETE USER
    DATA idd TYPE zuserid_delement VALUE 1.
    MODIFY ENTITIES OF zi_user_management
      ENTITY User
      DELETE FROM VALUE #( ( Id = lv_new_id ) ).

    COMMIT ENTITIES.
    out->write( '--- User Deleted ---' ).

  ENDMETHOD.
ENDCLASS.
