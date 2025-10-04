<body class="" style="background: #3399ff;">

  <div class="container">
	<!--<a href="index.php?c=principal&a=prueba">Iniciar</a>-->
    <!-- Outer Row -->
    <div class="row justify-content-center my-3">

      <div class="col-xl-10 col-lg-12 col-md-9">

        <div class="card o-hidden border-0 shadow-lg my-5">
          <div class="card-body p-0">
            <!-- Nested Row within Card Body -->
            <div class="row">
              <!--<div class="col-lg-6 d-none d-lg-block bg-login-image"></div>-->
              <div class="col-lg-12">
                <div class="p-5">
                  <div class="text-center">
                  <img src="./assets/img/logo_onlyone.png" alt="logo_onlyone">
                  <br><br>                
                  </div>
                  <form name="formLogin" method="post" action="?c=home&a=login" id="formLogin" >
                    <div class="input-group mb-3">
                      <!--<div class="input-group-prepend">
                        <span class="input-group-text" id="basic-addon1"><i class="far fa-user"></i></span>
                      </div>-->
                      <input type="text" class="form-control form-control-user" id="nnombre" aria-describedby="emailHelp" placeholder="Ingrese su correo..." name="nnombre">
                    </div>
                    <div class="input-group mb-3">
                    <!--<div class="input-group-prepend">
                        <span class="input-group-text" id="basic-addon1"><i class="far fa-key"></i></span>
                      </div>-->
                      <input type="password" class="form-control form-control-user" id="npassword" placeholder="Ingrese su contraseña..." name="npassword">
                    </div>
                    <button class="btn agregar btn-block" type="submit" style="background: #3399ff !important; color: white !important;	border-color: white !important;">
                      Iniciar Sesión
                    </button>

                    <hr>
                    <div class="msj"> </div>
                  </form>
                  <div class="text-center">
                    <!--<a class="small" href="index.php?c=principal&a=recuperarClave">Olvidó su contraseña?</a>-->
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

      </div>

    </div>

  </div> 
</body>

</html>
