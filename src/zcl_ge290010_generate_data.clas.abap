CLASS zcl_GE290010_generate_data DEFINITION
PUBLIC
FINAL
CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: delete_demo_data.
    METHODS: generate_demo_data.

ENDCLASS.

CLASS zcl_GE290010_generate_data IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.

    delete_demo_data(  ).
    out->write( 'Table entries deleted' ).

    generate_demo_data(  ).
    out->write( 'Demo data was generated' ).

  ENDMETHOD.

  METHOD delete_demo_data.
    DELETE FROM zGE290010.
    COMMIT WORK.
  ENDMETHOD.


  METHOD generate_demo_data.
    DATA: demo_data_line TYPE zGE290010,
          demo_data      TYPE STANDARD TABLE OF zGE290010.
    DATA number TYPE n LENGTH 3 .
    DATA long_time_stamp TYPE timestampl.

    WHILE number < 10.
      number += 1.
      demo_data_line-client = '100'.
      demo_data_line-order_uuid = xco_cp=>uuid( )->value.
      demo_data_line-order_id = number .         " Unique order_id: '00000001', '00000002', ...
      demo_data_line-ordered_item = |HT-1{ number }|.        " Unique ordered_item: 'HT-1001', 'HT-1002', ...
      demo_data_line-order_quantity = '0001'.
      demo_data_line-total_price = '10.00'.
      demo_data_line-currency = 'EUR'.
      demo_data_line-requested_delivery_date = xco_cp=>sy->date( )->as( xco_cp_time=>format->abap )->value.
      demo_data_line-created_by = xco_cp=>sy->user( )->name.
      demo_data_line-created_at = long_time_stamp.
      demo_data_line-last_changed_by = xco_cp=>sy->user( )->name.
      demo_data_line-last_changed_at = long_time_stamp.
      demo_data_line-local_last_changed_at = long_time_stamp.

      APPEND demo_data_line TO demo_data.
    ENDWHILE.

    INSERT zGE290010 FROM TABLE @demo_data.
    COMMIT WORK.

    CLEAR demo_data.
  ENDMETHOD.

ENDCLASS.
