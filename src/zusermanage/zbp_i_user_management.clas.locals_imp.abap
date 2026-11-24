CLASS lhc_User DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE User.

    METHODS validateAge FOR VALIDATE ON SAVE
      IMPORTING keys FOR User~validateAge.

    METHODS validateName FOR VALIDATE ON SAVE
      IMPORTING keys FOR User~validateName.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR User RESULT result.
ENDCLASS.

CLASS lhc_User IMPLEMENTATION.

  METHOD earlynumbering_create.
    SELECT MAX( id ) FROM zdt_users INTO @DATA(lv_max_id).

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
      lv_max_id += 1.

      APPEND VALUE #( %cid = <entity>-%cid
                      Id   = lv_max_id ) TO mapped-user.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateAge.
    READ ENTITIES OF zi_user_management IN LOCAL MODE
      ENTITY User
      FIELDS ( Age ) WITH CORRESPONDING #( keys )
      RESULT DATA(users).

    LOOP AT users ASSIGNING FIELD-SYMBOL(<user>).
      IF <user>-Age < 18.
        APPEND VALUE #( %tky = <user>-%tky ) TO failed-user.
        APPEND VALUE #( %tky = <user>-%tky
                        %msg = new_message_with_text( text = 'Age must be >= 18' ) ) TO reported-user.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateName.
    READ ENTITIES OF zi_user_management IN LOCAL MODE
      ENTITY User
      FIELDS ( Firstname Lastname ) WITH CORRESPONDING #( keys )
      RESULT DATA(users).

    LOOP AT users ASSIGNING FIELD-SYMBOL(<user>).
      IF NOT matches( val = <user>-Firstname regex = '^[a-zA-Z]+$' ) OR
         NOT matches( val = <user>-Lastname regex = '^[a-zA-Z]+$' ).

        APPEND VALUE #( %tky = <user>-%tky ) TO failed-user.
        APPEND VALUE #( %tky = <user>-%tky
                        %msg = new_message_with_text( text = 'Names must contain only letters' ) ) TO reported-user.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
