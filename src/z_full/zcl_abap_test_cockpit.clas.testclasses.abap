*"* use this source file for your ABAP unit test classes
class ltcl_ definition final for testing
  duration short
  risk level harmless.

  private section.
    methods:
      test_success for testing raising cx_static_check.

endclass.


class ltcl_ implementation.

  method test_success.
    cl_abap_unit_assert=>fail( 'Implement your first test here' ).
  endmethod.

endclass.
