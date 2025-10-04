<div class="container-fluid">
  <div class="row brand-color-grey-date">
    <div class="col-11 col-sm-11 col-md-11 col-lg-11 col-xl-11 update-info d-none d-sm-block">
      Actualizado: <?php echo date("d/m/Y"). ' a las '.date("h:i a");?>
    </div>
  </div>

  <div class="row">
    <div class="col-12 col-sm-12 col-md-11 col-lg-11 col-xl-11">
      <div class="border-table">
        <div class="row">
        
          <!--Graficos-->
          <div class="col-md-6 mt-5">
            <div class="container-fluid">
                <canvas id="popChart" width="600" height="400"></canvas>
            </div>
          </div>

          <br><br>
          <!--Bancos-->
          <div class="col-md-6 mt-4">

            <div class="card mb-3">
              <div class="row no-gutters">
                <div class="card-body bodybancos">
                  <div class="row">

                    <!--Imagen Bancos-->
                    <div class="">
                      <img class="mercantil" src="./assets/img/logo_bancomercantil.png" alt="logo_bancomercantil">
                    </div>

                    <!--Saldo Bancos-->
                    <div class="ml-3">
                      <div>
                        <div>
                          <a href="#">
                            <p class="marginp" allign="justify">Pagos Recibidos:&nbsp;&nbsp;&nbsp; Bs. 10.000.000</p>
                          </a>
                          <a href="#">
                            <p class="marginp" allign="justify">Pagos Conciliados: Bs. 7.800.000</p>
                          </a>
                          <a href="#">
                            <p class="marginp" allign="justify">Pagos Pendientes:&nbsp; Bs. 2.200.000</p>
                          </a>
                        </div>
                      </div>
                    </div>

                  </div>
                </div>
              </div>
            </div>

          </div>
        </div>

        <!--Alertas y Notificaciones-->
        <div class="card bodyalertas mt-3">      
            <h5 class="letrasmodal ml-1">Alertas y Notificaciones</h5>

            <div class="alert alert-primary mt-3" role="alert">
              A simple primary alert with <a href="#" class="alert-link">an example link</a>. Give it a click if you like.
            </div>
            <div class="alert alert-success" role="alert" style="margin-top: -5px;">
              A simple success alert with <a href="#" class="alert-link">an example link</a>. Give it a click if you like.
            </div>

         </div>
  

      </div>
    </div>