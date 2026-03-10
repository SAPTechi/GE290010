@EndUserText.label: 'Custom entity for products from S4'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_GE290010_PRODUCT_API'
define custom entity ZI_GE290010_VH_PRODUCTS
{
  key Product : abap.char( 40 );
}
