<?php
require_once 'model/model.login.php';

class Home_Controller {
    
		private $model;
    
    public function __CONSTRUCT() {
		$this->model = new Home_Model();
		$this->res=-1;
	}
	public function index(){
		require_once 'view/header2.php';
    require_once 'view/login.php';
    require_once 'view/footer.php';
	}
	public function login(){
		if(isset($_REQUEST['nnombre']) and  isset($_REQUEST['npassword'])):
			$this->model->referencia=$_REQUEST['nnombre'];
			$this->model->passwd=$_REQUEST['npassword'];
			$this->res=$this->model->login();
		  if($this->res==-1):
			echo '<p class="text-center alert alert-danger">Credenciales Invalidas</p>';
			else:
			session_name("onlyone");
			session_start();
			$_SESSION['usuario']=$this->res['id'];
			$_SESSION['nombre']=$this->res['nombre'];
			echo '<p class="text-center alert alert-success">Usuario Valido...</p>';
			echo '<script>setTimeout(function () {
				window.location.href = "?c=app&a=cuentas";
		 }, 1000);</script>';
			endif;
		else:
			echo '<p class="text-center alert alert-danger">Por favor Ingrese Usuario Contraseña</p>';
		endif;
	}

}