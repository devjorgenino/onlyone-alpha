<div class="container-fluid">
  <div class="row brand-color-grey-date">
    <div class="col-10 col-sm-10 col-md-10 col-lg-10 col-xl-10 update-info d-none d-sm-block">
      Actualización: <?php echo date("d/m/Y"). ' a las '.date("h:i a");?>
    </div>
  </div>
  <div class="row justify-content-md-center bank-container">



    <div class="col-12 col-sm-12 col-md-10 col-lg-10 col-xl-10 brand-color brand-box">

      <div class="row justify-content-md-center" id="">
        <div></div>

        <div class="col-12 col-sm-12 col-md-12 col-lg-4 col-xl-4 d-none d-sm-none d-md-none d-lg-none d-xl-none">
          <div class="row justify-content-md-center balance-separator">
            <div class="col-4 col-sm-4 col-md-4 col-lg-4 col-xl-4 reduced-padding">
              <img class="mercantil" src="./assets/img/logo_bancomercantil.png" alt="logo_bancomercantil">
            </div>
            <div class="col-8 col-sm-8 col-md-8 col-lg-8 col-xl-8 blue-font account-info">
              <span class="account-number">0105************2009</span>
              <br>
              <span style="font-size: 12px;">CORRIENTE</span>
            </div>
          </div>
        </div>


        <div class="col-12 col-sm-12 col-md-12 col-lg-4 col-xl-4 blue-font balance-info ">
          <br>
          <span class="balance-number">Bs.<?php echo(number_format($this->sc[0]['totalsc'], 2, ",", ".")); ?></span>
          <br>
          <span class="balance-label">SALDO DISPONIBLE</span>
        </div>


        <div class="col-12 col-sm-12 col-md-12 col-lg-4 col-xl-4 blue-font final-balance-info d-none d-sm-block">
          <span class="balance-number">Bs.<?php echo(number_format($this->sc[0]['totalsc'], 2, ",", ".")); ?></span>
          <br>
          <span class="balance-label">SALDO TOTAL</span>

          <br>

          <span class="balance-number">Bs. <?php echo(number_format($saldo, 2, ",", ".")); ?></span>
          <br>
          <span class="balance-label">SALDO DIFERIDO</span>
          <br>
        </div>

      </div>

    </div>

    <div class="col-12 col-sm-12 col-md-2 col-lg-2 col-xl-2 latter-message" id="texto">
      TASA DEL DÍA
      <br>
      <span class="brand-color-azul">&nbsp;
        <?php 
            $url = 'https://s3.amazonaws.com/dolartoday/data.json'; 
            //$url = 'http://api.bitcoinvenezuela.com/DolarToday.php?json=yes';
            $obj = json_decode(file_get_contents($url), true); 
            echo 'Bs. '.$obj["USD"]["transferencia"]; 
            //var_dump($obj); 
          ?>
      </span>
    </div>
  </div>
  <div class="row brand-color-grey-date">
    <div class="col-12 col-sm-12 col-md-12 col-lg-12 col-xl-12 update-info d-block d-sm-none">
      Actualización: <?php echo date("d/m/Y"). ' a las '.date("h:i a");?>
    </div>
  </div>
  <br class="d-none d-sm-block">
  <div class="row">
    <div class="col-12 col-sm-12 col-md-10 col-lg-10 col-xl-10">
      <div class="border-table">
        <div class="table-responsive">
          <table class="table table-hover records-table text-center nowrap display" id="tablaMovimiento" width="100%"
            cellspacing="0">
            <thead>
              <tr class="text-center">
                <th>FECHA</th>
                <th>BANCO</th>
                <th>CATEGORIA</th>
                <th>REFERENCIA</th>
                <th>DESCRIPCIÓN</th>
                <th>MONTO</th>
                <th>ACCIONES</th>
              </tr>
            </thead>
            <tfoot>
              <tr>
                <th></th>
                <th></th>
                <th></th>
                <th></th>
                <th></th>
                <th></th>
                <th></th>
              </tr>
            </tfoot>
          </table>
        </div>
      </div>
    </div class="text-center alert-info">

    <div class="col-1 col-sm-1 col-md-1 col-lg-1 col-xl-1 utility-panel">
       <p>
        <a class="" href="#" id="excel" >
          <img src="./assets/img/icono_doc_excel.png" alt="icono_doc_excel" style="width: 45%;">
        </a>
        <a class="" href="#" id="csv">
          <img src="./assets/img/icono_doc_cvs.png" alt="icono_doc_cvs" style="width: 45%;">
        </a>
      </p>
      <p>
        <a class="" href="#" id="pdf">
          <img src="./assets/img/icono_doc_pdf.png" alt="icono_doc_pdf" style="width: 45%;">
        </a>
        <a class="" href="#" id="print">
          <img src="./assets/img/icono_doc_print.png" alt="icono_doc_print" style="width: 45%;">
        </a>
      </p>

    </div>


    <?php require_once 'modal/modalMovimiento.php'; ?>

    </div>