*class ltcl_ definition final for testing
*  duration short
*  risk level harmless.
*
*  private section.
*    methods:
*      first_test for testing raising cx_static_check.
*endclass.
*
*
*class ltcl_ implementation.
*
*  method first_test.
*    cl_abap_unit_assert=>fail( 'Implement your first test here' ).
*  endmethod.
*
*endclass.

CLASS ltcl_user_crud_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CLASS-DATA: gv_cds_test_env TYPE REF TO if_cds_test_environment.

    CLASS-METHODS: class_setup, class_teardown.
    METHODS: setup, teardown.

    METHODS: test_crud_lifecycle FOR TESTING RAISING cx_static_check.
ENDCLASS.


CLASS ltcl_user_crud_test IMPLEMENTATION.

  METHOD class_setup.
    gv_cds_test_env = cl_cds_test_environment=>create( i_for_entity = 'ZI_USER_MANAGEMENT' ).
  ENDMETHOD.

  METHOD class_teardown.
    gv_cds_test_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    gv_cds_test_env->clear_doubles( ).
  ENDMETHOD.

  METHOD teardown.
    ROLLBACK ENTITIES.
  ENDMETHOD.

  METHOD test_crud_lifecycle.
    MODIFY ENTITIES OF zi_user_management
      ENTITY User
      CREATE FIELDS ( Firstname Lastname Age Salary Active Role )
      WITH VALUE #( ( %cid = 'CID_1' Firstname = '' Lastname = 'Doe'
                      Age = 300 Salary = 5000 Active = abap_true Role = 'Developer' ) )
      MAPPED DATA(ls_mapped)
      FAILED DATA(ls_failed)
      REPORTED DATA(ls_reported).

    cl_abap_unit_assert=>assert_initial( act = ls_failed ).
    cl_abap_unit_assert=>assert_not_initial( act = ls_mapped-user ).

    DATA(lv_new_id) = ls_mapped-user[ 1 ]-Id.
    cl_abap_unit_assert=>assert_not_initial( act = lv_new_id ).

    READ ENTITIES OF zi_user_management
      ENTITY User
      ALL FIELDS WITH VALUE #( ( Id = lv_new_id ) )
      RESULT DATA(lt_read_result)
      FAILED ls_failed.

    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_read_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5000 act = lt_read_result[ 1 ]-Salary ).

    MODIFY ENTITIES OF zi_user_management
      ENTITY User
      UPDATE FIELDS ( Salary )
      WITH VALUE #( ( Id = lv_new_id Salary = 6000 ) )
      FAILED ls_failed.

    cl_abap_unit_assert=>assert_initial( act = ls_failed ).

    READ ENTITIES OF zi_user_management
      ENTITY User
      FIELDS ( Salary ) WITH VALUE #( ( Id = lv_new_id ) )
      RESULT lt_read_result.

    cl_abap_unit_assert=>assert_equals( exp = 6000 act = lt_read_result[ 1 ]-Salary ).

    MODIFY ENTITIES OF zi_user_management
      ENTITY User
      DELETE FROM VALUE #( ( Id = lv_new_id ) )
      FAILED ls_failed.

    cl_abap_unit_assert=>assert_initial( act = ls_failed ).

    READ ENTITIES OF zi_user_management
      ENTITY User
      ALL FIELDS WITH VALUE #( ( Id = lv_new_id ) )
      RESULT lt_read_result.

    cl_abap_unit_assert=>assert_initial( act = lt_read_result ). " Nəticə boş olmalıdır
  ENDMETHOD.

ENDCLASS.

