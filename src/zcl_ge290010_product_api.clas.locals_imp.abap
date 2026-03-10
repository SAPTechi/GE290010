"! <p class="shorttext synchronized">OData request to read list "A_ClfnProduct"</p>
"!
"! <strong>GET</strong>:
"!   /A_ClfnProduct?$filter=Product eq 'Example123'
CLASS lcl_read_a_clfn_product DEFINITION FINAL.

  PUBLIC SECTION.

    TYPES tys_a_clfn_product_type TYPE zsc_ge290010_api_product=>tys_a_clfn_product_type.
    TYPES tyt_a_clfn_product_type TYPE STANDARD TABLE OF tys_a_clfn_product_type WITH DEFAULT KEY.
    "! <p class="shorttext synchronized">Filter range for property PRODUCT.</p>
    TYPES tyt_range_product       TYPE RANGE OF tys_a_clfn_product_type-product.


    "! <p class="shorttext synchronized">Constructor</p>
    "!
    "! @parameter io_client_proxy | Client Proxy - connected to the remote service
    METHODS constructor
      IMPORTING
        io_client_proxy TYPE REF TO /iwbep/if_cp_client_proxy.

    "! <p class="shorttext synchronized">Execute the request</p>
    METHODS execute
      IMPORTING
        it_range_product TYPE tyt_range_product OPTIONAL
        i_top            TYPE i OPTIONAL
        i_skip           TYPE i OPTIONAL
      RETURNING
        VALUE(rt_entity) TYPE tyt_a_clfn_product_type.


  PRIVATE SECTION.

    DATA:
      "! <p class="shorttext synchronized">Client Proxy</p>
      mo_client_proxy   TYPE REF TO /iwbep/if_cp_client_proxy,
      "! <p class="shorttext synchronized">Filter</p>
      mo_filter         TYPE REF TO /iwbep/if_cp_filter_node,
      "! <p class="shorttext synchronized">Filter factory</p>
      mo_filter_factory TYPE REF TO /iwbep/if_cp_filter_factory.


    "! <p class="shorttext synchronized">Add a range (select option) to the filter</p>
    "!
    "! @parameter iv_property_path | Property path - from an entity to a primitive property
    "! @parameter it_range         | Range (select option) for the primitive property
    "! @parameter iv_currency_code     | <p class="shorttext synchronized" lang="en">Currency Key</p>
    "! Currency key has to be supplied if the property addressed has a reference to a currency property. It will be added to the resulting filter tree and used for conversion.
    "! @parameter iv_measure_unit_code | <p class="shorttext synchronized" lang="en">Unit of Measurement</p>
    "! Unit of measurement has to be supplied if the property addressed has a reference to a unit property. It will be added to the resulting filter tree and used for conversion.
    METHODS add_range_to_filter
      IMPORTING
        iv_property_path     TYPE /iwbep/if_cp_runtime_types=>ty_property_path
        it_range             TYPE STANDARD TABLE
        iv_currency_code     TYPE waers_curc OPTIONAL
        iv_measure_unit_code TYPE msehi OPTIONAL
      RAISING
        /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Prepare the filter</p>
    "!
    "! @parameter io_request | Request
    METHODS prepare_filter
      IMPORTING
        io_request TYPE REF TO /iwbep/if_cp_request_read_list
      RAISING
        /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Set the filter into the request</p>
    "!
    "! @parameter io_request | Request
    METHODS set_filter
      IMPORTING
        io_request TYPE REF TO /iwbep/if_cp_request_read_list
      RAISING
        /iwbep/cx_gateway.

ENDCLASS.


CLASS lcl_read_a_clfn_product IMPLEMENTATION.

  METHOD constructor.
    " For client proxy documentation see
    " https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/420dbc69cdf04da4a850bb21114c80f4.html
    mo_client_proxy = io_client_proxy.

  ENDMETHOD.


  METHOD execute.

    DATA:
      lo_request  TYPE REF TO /iwbep/if_cp_request_read_list,
      lo_resource TYPE REF TO /iwbep/if_cp_resource_list,
      lx_gateway  TYPE REF TO /iwbep/cx_gateway,
      lx_remote   TYPE REF TO /iwbep/cx_cp_remote.


    TRY.
        lo_resource = mo_client_proxy->create_resource_for_entity_set( 'A_CLFN_PRODUCT' ).

        lo_request = lo_resource->create_request_for_read( ).

        prepare_filter( lo_request ).

        add_range_to_filter( iv_property_path = 'PRODUCT'
                             it_range         = it_range_product ).

        set_filter( lo_request ).

"begin of insert
     IF i_top > 0 .
       lo_request->set_top( i_top ).
     ENDIF.
     lo_request->set_skip( i_skip ).
     "end of insert
        lo_request->execute(
                 )->get_business_data( IMPORTING et_business_data = rt_entity ).

      CATCH /iwbep/cx_cp_remote INTO lx_remote.
        RAISE SHORTDUMP lx_remote.
        " Handle remote exception instead of SHORTDUMP
        "  lx_remote->get_text( )
        "  lx_remote->http_status_code
        "  lx_remote->s_odata_error-message

      CATCH /iwbep/cx_gateway INTO lx_gateway.
        RAISE SHORTDUMP lx_gateway.
        " Handle exception instead of SHORTDUMP

    ENDTRY.

  ENDMETHOD.


  METHOD add_range_to_filter.

    CHECK it_range IS NOT INITIAL.

    IF mo_filter IS BOUND.
      mo_filter = mo_filter->and( mo_filter_factory->create_by_range( iv_property_path     = iv_property_path
                                                                      it_range             = it_range
                                                                      iv_currency_code     = iv_currency_code
                                                                      iv_measure_unit_code = iv_measure_unit_code ) ).

    ELSE.
      mo_filter = mo_filter_factory->create_by_range( iv_property_path     = iv_property_path
                                                      it_range             = it_range
                                                      iv_currency_code     = iv_currency_code
                                                      iv_measure_unit_code = iv_measure_unit_code ).

    ENDIF.

  ENDMETHOD.


  METHOD prepare_filter.
    mo_filter_factory = io_request->create_filter_factory( ).
  ENDMETHOD.


  METHOD set_filter.
    CHECK mo_filter IS BOUND.
    io_request->set_filter( mo_filter ).
  ENDMETHOD.

ENDCLASS.
