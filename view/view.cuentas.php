<div class="row">
  <div class="col-12 col-sm-12 col-md-11 col-lg-11 col-xl-11">
    <div class="border-table">
      <div class="col-md-12 text-right">
        <a data-toggle="modal" data-target=".productos" class="btn btn-sm agregar"><i
            class="fa fa-user-plus fa-2x float-right" aria-hidden="true"></i> </a>
      </div>
      <br>
      <div class="row">
        <div class="col-md-12">
          <div class="alert alert-dismissible" style="display:none" id="msjciudade"></div>
        </div>
      </div>
      <div class="table-responsive">
        <table class="table table-hover records-table nowrap text-center no-footer" id="dataTableCuentas" width="100%" cellspacing="0">
          <thead>
            <tr class="text-center">
              <th>N° CUENTA</th>
              <th>BANCO</th>
              <th>FECHA SALDO</th>
              <th>SALDO</th>
              <th>ESTATUS</th>
              <th>ACCIONES</th>
            </tr>
          </thead>
        </table>
      </div>
    </div>
  </div>


  <?php require_once 'view/modal/cuentas.php';?>