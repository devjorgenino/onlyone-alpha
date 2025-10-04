<?php 
require_once("model/model.app.php");

class App_Controller {

		private $model;
		public $cuenta;
		public $p,$b;

    public function __CONSTRUCT() {
		$this->model = new App_Model();
		$this->modelBancoCuenta=new Banco_Cuenta();

    }
	private function require_safe($file) {
		try {
			if (! @include_once($file)) // @ - to suppress warnings,
			// you can also use error_reporting function for the same purpose which may be a better option
  				throw new Exception("Opción no disponible...");
			// or
			if (!file_exists($file))
  				throw new Exception("Opción no disponible...");
			else
  				require_once($file);
		} catch(Exception $e) {
  			echo "Message : " . $e->getMessage();
  			echo "Code : " . $e->getCode();
		}
	}
	/**INICIO APLICACION DE PAGOS**/
	public function AppPagos(){
		require_once 'view/header.php';
		$this->ct_reporte();//cargasFacturas
		require_once 'view/app/index.php';
		require_once 'view/footer.php';
	}
	public function inicio(){
		require_once 'view/app/inicio.php';
	}
	/** conciliacion **/
	public function procesarConciliacion(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		switch ($_REQUEST['tipo']) {
			case '1':
				$this->conciliar($usuario);
			break;
			case '2':
				echo '<script>$("#c_reportePago").modal("hide");</script>';
				echo '<script>$("#d_desarrollo").modal("show");</script>';
			break;
			case '3':
				echo '<script>$("#c_reportePago").modal("hide");</script>';
				echo '<script>$("#d_desarrollo").modal("show");</script>';
			break;
			
			default:
				echo 'opcion no valida';
				break;
		}
	}
	/** conciliacion **/
	/* conciliacion */
	public function conciliacion(){
        require_once 'view/header.php';
		$this->ct_conciliacion();//cargasFacturas
        require_once 'view/app/conciliacion.php';
        require_once 'view/footer.php';

	}
	public function ct_conciliacion(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		$res = $this->model->apppagos->reportes_conciliacion($usuario);
		$this->p="";
		if($res==-1){ 
			$this->p.='
						<tr>
							<td colspan="7" class="text-center">No existe Reporte de Pago</td>
						<tr>
				      ';
		}else{
			foreach($res as $row):
				$date = new DateTime($row['fecha_reporte']);
					$this->p.='<tr>
								<td>'.$row['id_reporte'].'</td>
								<td>'.$row['total_c'].'</td>
								<td>'.$row['total_nc'].'</td>
								<td>'.$row['total_ncm'].'</td>
								<td>'.$date->format('Y-m-d H:i:s').'</td>
								<td><div class="btn-group" role="group" aria-label="Basic example">
								<button type="button" class="btn btn-success btn-sm"  title="Ver Reporte" data-toggle="modal" data-target="#d_desarrollo" id="ver" data-id="'.$row['id_reporte'].'"><i class="fa fa-eye"></i></button>
								<button type="button" class="btn btn-info btn-sm"  title="Imprimir Reporte " data-toggle="modal" data-target="#d_desarrollo" id="ver" data-id="'.$row['id_reporte'].'"><i class="fa fa-print"></i></button>
								</div></td>
							</tr>';
			endforeach;
		}
		
	}
	/** Reporte de Pago **/
	public function balances(){
		$this->ct_reporte();//cargasFacturas
		require_once 'view/app/balances.php';
	}
	public function conciliar($usuario){

		//conciliacion mismo bancos
		$res_mb = $this->model->apppagos->APP_e_concialiacion($usuario);
		$total_cmb= pg_affected_rows($res_mb);
		//conciliacion mismo bancos	

		//conciliacion otros  bancos BANESCOS
		$res_obb = $this->model->apppagos->conciliacion_OB_banesco($usuario);
		$total_cobb= pg_affected_rows($res_obb);
		//conciliacion otros  bancos BANESCOS

		//conciliacion otros  bancos BOD
		$res_obbod = $this->model->apppagos->conciliacion_OB_bod($usuario);
		$total_cobBOD= pg_affected_rows($res_obbod);
		//conciliacion otros  bancos BOD

		//conciliacion otros  bancos BNC
		$res_obbnc = $this->model->apppagos->conciliacion_OB_bnc($usuario);
		$total_cobBNC= pg_affected_rows($res_obbnc);
		//conciliacion otros  bancos BNC


		/***********************************************************/
		//conciliacion mismo bancos md
		$res = $this->model->apppagos->APP_e_concialiacionmd($usuario);
		$total_cmb_md= pg_affected_rows($res);
		//conciliacion mismo bancos	md

		//conciliacion otros  bancos BOD md
		$res = $this->model->apppagos->conciliacion_OB_bodmd($usuario);
		$total_cobBOD_md= pg_affected_rows($res);
		//conciliacion otros  bancos BOD md

		//conciliacion otros  bancos BNC md
		$res = $this->model->apppagos->conciliacion_OB_bncmd($usuario);
		$total_cobBNC_md= pg_affected_rows($res);
		//conciliacion otros  bancos BNC md
		/***********************************************************/

		$total_c=0;
		$total_c=$total_cmb+$total_cobb+$total_cobBOD+$total_cobBNC;
		$total_c_md=0;
		$total_c_md_md=$total_cmb_md+$total_cobBOD_md+$total_cobBNC_md;

		if(($total_c>0) or $total_c_md_md>0 ):
			echo $this->alertas(1,"Proceso de Conciliación Exitosa");
			$conciliacion = $this->model->generarConciliacionReporte($usuario,$total_c,$this->model->apppagos->reporte_pendientes($usuario),$total_c_md_md);
				if(pg_affected_rows($conciliacion)):
					$n_reporte=pg_fetch_all($conciliacion)[0]['id'];
					echo $this->alertas(1,"Reporte Generado");
					//pendiente validacion
					$this->conciliacion_reporte($res_mb,$n_reporte,$usuario);
					$this->conciliacion_reporte($res_obb,$n_reporte,$usuario);
					$this->conciliacion_reporte($res_obbod,$n_reporte,$usuario);
					$this->conciliacion_reporte($res_obbnc,$n_reporte,$usuario);
					//pendiente validacion
				else:
					echo $this->alertas(3,pg_affected_rows($resc)."Error al Generar Reporte");
				endif;
		else:
			echo $this->alertas(2,"Registro vacio");	
		endif;
	}
	private function conciliacion_reporte($res,$n_reporte,$usuario){
		if(pg_affected_rows($res)>0):
			foreach (pg_fetch_all($res) as $row):
				$this->model->insertarConciliacionReporte($usuario,$n_reporte,$row['id']).'<br>';
			endforeach;
		endif;
	}
	public function actualizar_facturas_conciliadas($ret){
		$c=0;
		foreach($ret as $row):
			$res = $this->model->apppagos->actulizar_facturas_conciliadas($row['id']);
			if(pg_affected_rows($res)>0):
				$c++;
			endif;
		endforeach;
		return $c;
	}
	public function ct_reporte(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		$res = $this->model->apppagos->APP_ct_reporte($usuario);
		$this->p="";
		if($res==-1){ 
			$this->p.='
						<tr>
							<td colspan="9" class="text-center">No existe Reporte de Pago</td>
						<tr>
				      ';
		}else{
			foreach($res as $row):
                $this->p.='<tr>
                            <td>'.$row['id'].'</td>
                            <td>'.$row['fecha_pago'].'</td>
                            <td>'.ucwords($row['cuenta_detallada']).'</td>
                            <td>'.ucwords($row['nombre']).'</td>
                            <td class="d-none d-lg-none">'.ucwords($row['total_faturas']).'</td>
                            <td>'.ucwords($row['numero_operacion']).'</td>
                            <td>';
                             $this->p.=$this->babge($row['estatus_rep'],ucwords($row['nombreestatus']));
                             $this->p.='<td>'.number_format($row['monto'], 2,',','.').'</td>';
                            if($row['estatus_rep']==1):
                                $this->p.= '
                                    <td><div class="btn-group" role="group" aria-label="Basic example">
                                    <button type="button" class="btn reenviarrpago d-none btn-sm mr-1"  title="Reenviar" data-toggle="modal" data-target="#d_desarrollo" id="reenviar" data-id="'.$row['id'].'"><i class="fa fa-book"></i></button>
                                    <button type="button" class="btn verrpago btn-sm"  title="Ver" data-toggle="modal" data-target="#c_reporte" id="ver_reporte" data-id="'.$row['id'].'"><i class="fa fa-eye"></i></button>
                                    </div></td>';
                            else:
                                $this->p.= '
                                    <td><div class="btn-group" role="group" aria-label="Basic example">
                                    <button type="button" class="btn btn-success btn-sm"  title="Ver" data-toggle="modal" data-target="#c_reporte" id="ver" data-id="'.$row['id'].'"><i class="fa fa-eye"></i></button>
                                    </div></td>';
                            endif;
                            echo '
                        </tr>';
        	endforeach;
		}
		
	}
	public function c_reporte(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		$res = $this->model->apppagos->APP_c_reporte($_REQUEST['id']);
		echo '
					<div class="container">
					<div class="form-group row">
						<label for="inpuCuenta" class="col-sm-4 col-form-label"><i class="fa fa-university"
								aria-hidden="true"></i>
							Cuenta: </label>
						<div class="col-sm-8">
						<input type="text" class="form-control" value="'.$res[0]['cuenta_detallada'].'" readonly>
						</div>
					</div>
					<div class="form-group row">
						<label for="inputFecha" class="col-sm-4 col-form-label"><i class="fa fa-calendar" aria-hidden="true"></i>
							Fecha: </label>
						<div class="col-sm-8">
							<input type="text"  class="form-control" value="'.$res[0]['fecha_pago'].'"  readonly>
						</div>
					</div>

					<div class="form-group row">
						<label for="" class="col-sm-4 col-form-label"><i class="fas fa-envelope-open-text"></i>
							Facturas: </label>

						<div class="col-sm-8">
							<div class="row ">
								<div class="col-sm-6">
									<label for="numFactura" class="col-form-label">Numero de Factura:</label>
								</div>
								<div class="col-sm-6">
									<label for="Monto" class="col-form-label">Monto:</label>
								</div>
							</div>';
							foreach($res as $row):
								echo '
								<div class="row my-1">
									<div class="col-sm-6">
									<input type="text"  class="form-control"  value="'.$row['numero_factura'].'"  readonly>
									</div>
									<div class="col-sm-6">
									<input type="text"  class="form-control" value="'.number_format($row['monto'], 2,',','.').'" readonly>
									</div>
								</div>';
							endforeach;
						echo '		
						</div>
					</div>

					<div class="form-group row">
						<label for="inputNumeroOperacion" class="col-sm-4 col-form-label"><i class="fa fa-info-circle"
								aria-hidden="true"></i>
							Número Operación: </label>
							<div class="col-sm-8">
							<div class="input-group">
							<input type="text"  class="form-control" value="'.$res[0]['numero_operacion'].'"  readonly>
							<div class="input-group-prepend">
							  <span class="input-group-text" id="inputGroupPrepend3">';
							  if($res[0]['movimiento']==0):
								echo   '<i class="fa fa-book danger"></i></span>';
							  else:
								echo   '<i class="fa fa-book danger" data-toggle="modal" data-target="#c_movimiento" data-id="'.$res[0]['movimiento'].'" style="color:#3399ff"
								aria-hidden="true"></i></span>';
							  endif;
							echo '
							</div>
						  </div>
						</div>
					</div>
					
					<div class="form-group row">
						<label for="gridCheck1" class="col-sm-4 col-form-label"><i class="fa fa-check"
								aria-hidden="true"></i>
							Tipo Operación:
						</label>
						<div class="col-sm-8">
						<input type="text"  class="form-control" value="'.ucwords($res[0]['tipo']).'" readonly>
						</div>
					</div>

					<div class="form-group row">
						<label for="inputCedula" class="col-sm-4 col-form-label"><i class="fa fa-address-card"
								aria-hidden="true"></i>
							Cédula o RIF: </label>
						<div class="col-sm-8">
							<div class="input-group mb-3">
							<input type="text"  class="form-control"  value="'.$res[0]['doc'].'" readonly>
							</div>
						</div>
					</div>

					<div class="form-group row">
						<label for="inputNombre" class="col-sm-4 col-form-label"><i class="fa fa-address-card"
								aria-hidden="true"></i>
							Nombre: </label>
						<div class="col-sm-8">
						<input type="text"  class="form-control"  value="'.$res[0]['nombre'].'" readonly>
						</div>
					</div>
					<div class="form-group row">
						<label for="inputEmail" class="col-sm-4 col-form-label"><i class="fas fa-envelope-open-text"></i>
							Su Correo Electrónico: </label>
						<div class="col-sm-8">
						<input type="text"  class="form-control"  value="'.$res[0]['email'].'" readonly>
						</div>
					</div>

					<div class="form-group row">
						<label for="inputMontoBs" class="col-sm-4 col-form-label"><i class="far fa-money-bill-alt"
								aria-hidden="true"></i>
							Monto Total Bs.:
						</label>
						<div class="col-sm-8">
						<input type="text"  class="form-control"  value="'.number_format($res[0]['total'], 2,',','.').'" readonly>
						</div>
					</div>
			</div>
			</div><!--Aqui termina reporte de pago-->
		';
	} 
	public function c_movimiento(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		$res = $this->model->consultarMovimiento($_REQUEST['id']);
		echo '
					<div class="container">
					<div class="form-group row">
						<label for="inpuCuenta" class="col-sm-4 col-form-label"><i class="fa fa-university"
								aria-hidden="true"></i>
							Banco: </label>
						<div class="col-sm-8">
						<input type="text" class="form-control" value="'.ucwords($res[0]['razon_social']).'" readonly>
						</div>
					</div>
					<div class="form-group row">
						<label for="inpuCuenta" class="col-sm-4 col-form-label"><i class="fa fa-university"
								aria-hidden="true"></i>
							Cuenta: </label>
						<div class="col-sm-8">
						<input type="text" class="form-control" value="'.$res[0]['cuenta'].'" readonly>
						</div>
					</div>
					<div class="form-group row">
						<label for="inputFecha" class="col-sm-4 col-form-label"><i class="fa fa-calendar" aria-hidden="true"></i>
							Fecha: </label>
						<div class="col-sm-8">
							<input type="text"  class="form-control" value="'.$res[0]['fecha'].'"  readonly>
						</div>
					</div>
					<div class="form-group row">
					<label for="inputFecha" class="col-sm-4 col-form-label"><i class="fa fa-calendar" aria-hidden="true"></i>
						Fecha Creación: </label>
					<div class="col-sm-8">
						<input type="text"  class="form-control" value="'.$res[0]['fecha_creacion'].'"  readonly>
					</div>
				</div>

					<div class="form-group row">
						<label for="inputNumeroOperacion" class="col-sm-4 col-form-label"><i class="fa fa-info-circle"
								aria-hidden="true"></i>
							Número Operación: </label>
							<div class="col-sm-8">
							<div class="input-group">
							<input type="text"  class="form-control" value="'.$res[0]['referencia'].'"  readonly>
						  </div>
						</div>
					</div>
					
					<div class="form-group row">
						<label for="gridCheck1" class="col-sm-4 col-form-label"><i class="fa fa-check"
								aria-hidden="true"></i>
							Descripción:
						</label>
						<div class="col-sm-8">
						<input type="text"  class="form-control" value="'.$res[0]['descripcion'].'" readonly>
						</div>
					</div>

					
					<div class="form-group row">
						<label for="inputMontoBs" class="col-sm-4 col-form-label"><i class="far fa-money-bill-alt"
								aria-hidden="true"></i>
							Monto Bs.:
						</label>
						<div class="col-sm-8">
						<input type="text"  class="form-control"  value="'.number_format($res[0]['monto'], 2,',','.').'" readonly>
						</div>
					</div>
			</div>
			</div><!--Aqui termina reporte de pago-->
		';
	} 
	public function reportesPagos(){
		$this->ct_reporte();//cargando usuario
		echo $this->p;
	}
	/** Reposte de PAgo  **/
	/** Facturas **/
	public function facturas(){
		$this->ct_facturas();//cargasFacturas
		require_once 'view/app/facturas.php';
	}

	public function n_factura(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		if($usuario==-1):
			$this->alertas(2,"Su session Ha Caducado");
		else:
			if(isset($_REQUEST['f_correo']) and isset($_REQUEST['f_cliente']) and isset($_REQUEST['f_numero']) and isset($_REQUEST['f_monto']) and isset($_REQUEST['f_fecha']) and isset($_REQUEST['f_descripcion'])):
				$_REQUEST['f_monto'] = str_replace('.' , '' , $_REQUEST['f_monto']);
                $_REQUEST['f_monto'] = str_replace(',' , '.' , $_REQUEST['f_monto']);
				$res = $this->model->apppagos->APP_n_factura($_REQUEST,$usuario);
				if($res==1):
					echo $this->alertas(1," Factura Generada");
					$this->notificaciones($_REQUEST['f_correo'],"Factura Pendiente Por Pagar","http://vps1.geekhack.net.ve/alpha/apppagos/index.php?codigo=".$usuario,"Se registro una factura a su nombre nro ".$_REQUEST['f_numero']);
					echo '<script>limpiarFormulario(2)</script>';
				else:
					echo $this->alertas(3," Ha ocurrido un error");
				endif;
			else:
				echo $this->alertas(2," Faltan Datos");
			endif;
		endif;

	}
	public function ct_facturas(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		$res = $this->model->apppagos->APP_ct_facturas($usuario);
		$this->p="";
		if($res==-1){ 
			$this->p.='
						<tr>
							<td colspan="8" class="text-center">No existe facturas registradas</td>
						<tr>
				      ';
		}else{
			foreach($res as $row):
					$this->p.='<tr>
								<td>'.$row['id'].'</td>
								<td>'.$row['numero'].'</td>
								<td>servicios</td>      
								<td>'.ucwords($row['nombre_cliente']).'</td>
								<td>'.number_format($row['monto'], 2,',','.').'</td>
								<td>'.$row['fecha'].'</td>
								<td>';
								$this->p.= $row['estatus_fact'] == 1 ? '<a href="#" class="badge badge-info">'.ucwords($row['estatuss']).'</a>' : '<a href="#" class="badge badge-warning">'.ucwords($row['estatuss']).'</a>';
								if($row['yes']!=1):
									$this->p.= '
										<td><div class="btn-group" role="group" aria-label="Basic example">
										<button type="button" class="btn btn-primary btn-sm"  title="Reenviar" data-toggle="modal" data-target="#d_desarrollo" id="reenviar" data-id="'.$row['id'].'"><i class="fa fa-envelope"></i></button>
										<button type="button" class="btn btn-danger btn-sm"  title="Eliminar" data-toggle="modal" data-target="#d_desarrollo" id="Eliminar" data-id="'.$row['id'].'"><i class="fa fa-trash"></i></button>
										</div></td>';
								else:
									$this->p.= '
										<td><div class="btn-group" role="group" aria-label="Basic example">
										<button type="button" class="btn btn-success btn-sm"  title="Ver" data-toggle="modal" data-target="#d_desarrollo" id="ver" data-id="'.$row['id'].'"><i class="fa fa-eye"></i></button>
										</div></td>';
								endif;
								echo '
							</tr>';
			endforeach;
		}
		
	}
	public function cargarFactura(){
		$this->ct_facturas();//cargando usuario
		echo $this->p;
	}
	public function cn_factura(){
		$res = $this->model->apppagos->APP_cs_usuario($_REQUEST['email']);
		if($res!=-1):
			echo ucwords($res[0]['nombre']);
		else:
		echo $res; 
		endif;
	}
	/** Faturas **/

	/** Usuario **/
	public function usuario(){
		$this->ct_usuarios();//cargando usuario
		require_once 'view/app/usuarios.php';
	}
	public function n_usuario(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
			if($usuario==-1):
				$this->alertas(2,"Su session Ha Caducado");
			else:
				if(isset($_REQUEST['correo']) and isset($_REQUEST['nivel'])):
					$code=$this->generarCodigo(30);
					$res = $this->model->apppagos->APP_n_usuario($_REQUEST,$code,$usuario);
					if($res==1):
						echo $this->alertas(1," Invitación Enviada");
						 $this->notificaciones($_REQUEST['correo'],"Invitacion de Aplicacion","http://vps1.geekhack.net.ve/alpha/apppagos/index.php?code=".$code,"Invitacion de Registro");
						echo '<script>limpiarFormulario(1)</script>';
					else:
						echo $this->alertas(3," Ha ocurrido un error");
					endif;
				else:
					echo $this->alertas(2," Faltan Datos");
				endif;
			endif;

	}
	public function v_usuario(){
		session_name("onlyone");
		session_start();
		if($this->obtenerUsuario()==-1):
			$this->alertas(2,"Su session Ha Caducado");
		else:
			if(isset($_REQUEST['correo'])):
				$res = $this->model->apppagos->APP_v_usuario($_REQUEST['correo']);
				if($res[0]['v_u']>0):
					echo $this->alertas(2," Email Se Encuentra Registrado!");
				elseif($res[0]['v_i']>0):
					echo $this->alertas(2," Email con invitación enviada!");
				else:
					echo $this->alertas(1," Usuario Valido");
					print_r($res[0]['v_u']);
				endif;
			else:
			endif;
		endif;
	}
	public function ct_usuarios(){
		session_name("onlyone");
		session_start();
		$usuario=$this->obtenerUsuario();
		$res = $this->model->apppagos->APP_ct_usuario($usuario);
		$this->p="";
		if($res==-1){ 
			$this->p.='
						<tr>
							<td colspan="7" class="text-center">No existe Invitaciones Registradas</td>
						<tr>
				      ';
		}else{
			foreach($res as $row):
					$this->p.='<tr>
								<td>'.$row['id'].'</td>
								<td>'.ucwords($row['email']).'</td>
								<td>Empresa</td>
								<td>'.ucwords($row['roll']).'</td>
								<td>'.$row['fecha_creacion'].'</td>
								<td>';
								$this->p.= $row['yes'] == 1 ? '<a href="#" class="badge badge-success">Confirmado</a>' : '<a href="#" class="badge badge-warning">No Confirmado</a>';
								if($row['yes']!=1):
									$this->p.= '
										<td><div class="btn-group" role="group" aria-label="Basic example">
										<button type="button" class="btn btn-primary btn-sm"  title="Reenviar" data-toggle="modal" data-target="#d_desarrollo" id="reenviar" data-id="'.$row['id'].'"><i class="fa fa-envelope"></i></button>
										<button type="button" class="btn btn-danger btn-sm"  title="Eliminar" data-toggle="modal" data-target="#d_desarrollo" id="Eliminar" data-id="'.$row['id'].'"><i class="fa fa-trash"></i></button>
										</div></td>';
								else:
									$this->p.= '
										<td><div class="btn-group" role="group" aria-label="Basic example">
										<button type="button" class="btn btn-success btn-sm"  title="Ver" data-toggle="modal" data-target="#d_desarrollo" id="ver" data-id="'.$row['id'].'"><i class="fa fa-eye"></i></button>
										</div></td>';
								endif;
								echo '
							</tr>';
			endforeach;
		}
		
	}
	public function cargarUsuario(){
		$this->ct_usuarios();//cargando usuario
		echo $this->p;
	}
	private function generarCodigo($longitud){
        $key = '';
        $pattern = '1234567890abcdefghijklmnopqrstuvwxyz';
        $max = strlen($pattern)-1;
        for($i=0;$i < $longitud;$i++) $key .= $pattern{mt_rand(0,$max)};
        return $key;
	}
	private function obtenerUsuario(){
			if (isset($_SESSION['usuario'])) { 
				return $_SESSION['usuario'];
			}else{
				return -1;
			}
	}
	/** Usuario **/
	/**  Globales **/
	private function babge($id,$msj){
		switch ($id) {
			case 1:
			return  '<a href="#" class="badge badge-info">'.$msj.'</a>';
				break;
			case 2:
			return  '<a href="#" class="badge badge-success">'.$msj.'</a>';
				break;	
			case 3:
			return  '<a href="#" class="badge badge-warning">'.$msj.'</a>';
				break;		
			case 4:
			return  '<a href="#" class="badge badge-danger">'.$msj.'</a>';
				break;		
		}
	}
	private function alertas($id,$msj){
		switch ($id) {
			case 1:
			echo  '
				<div class="alert alert-success alert-dismissible fade show text-center" role="alert">
				<strong><i class="fa fa-check"></i> Exito! </strong>'.$msj.'
				<button type="button" class="close" data-dismiss="alert" aria-label="Close">
				<span aria-hidden="true">&times;</span>
			    </button>
				</div>
				';
				break;
			case 2:
			echo  '
				<div class="alert alert-warning alert-dismissible fade show text-center" role="alert">
				<strong><i class="fas fa-skull-crossbones"></i> Oop! </strong>'.$msj.'
				<button type="button" class="close" data-dismiss="alert" aria-label="Close">
				<span aria-hidden="true">&times;</span>
			    </button>
				</div>
				';
				break;	
			case 3:
			echo '
				<div class="alert alert-danger alert-dismissible fade show text-center" role="alert">
				<strong><i class="fa fa-exclamation-triangle"></i> Error!</strong>'.$msj.'
				<button type="button" class="close" data-dismiss="alert" aria-label="Close">
				<span aria-hidden="true">&times;</span>
			    </button>
				</div>
				';
				break;		
		}
	}
	public function notificaciones($usuario,$tipo,$enlace,$asunto){
		$array = new \stdClass();
		$array->email=$usuario;
		$array->asunto=urlencode($asunto);
		$array->titulo= urlencode($tipo);
		$array->contenido=urlencode('Ingresa al siguiente enlace');
		$array->enlace=$enlace;
		$res=json_decode(file_get_contents("http://vps1.geekhack.net.ve/alpha/apppagos/email/emailPago.php?array=".serialize($array)));
		if($res==1):
		  return 1;
		else:
		  return -1;
		endif;
	  }
	/** Globales **/
	/**FINAL APLICACION DE PAGOS**/
	public function cuentas() {
		require_once 'view/header.php';
		$this->b=$this->model->cargarBancos();
		$this->p=$this->model->BuscarProductos();
        $this->require_safe('view/view.cuentas.php');
        require_once 'view/footer.php';
        echo '<script> cargarCuenta();</script>';
	}

	public function consultarMaestros() {
		$html="";
		$b=$this->model->cargarBancosTipo($_REQUEST['id']);
		if($this->b=-1):
			$html.="<option value='' >Selecione</option>";
			foreach($b as $r):
					$html.='<option value="'.$r['id'].'" data-cod="'.$r['codigo'].'">'.ucwords($r['razon_comercial']).'</option>';
			endforeach;
		else:
			return $html=-1;
		endif;
		print_r($html);
	}	
	
	public function consultarMaestrosD() {
		$html=  new \stdClass();
		$b=$this->model->cargarDivisaTipo($_REQUEST['id']);
		if($this->b=-1):
			$html->data="";
			$html->data.="<option value='' >Selecione</option>";
			foreach($b as $r):
			$html->data.='<option value="'.$r['id'].'" data-cod="'.$r['simbolo'].'">'.ucwords($r['nombre']).'</option>';
			endforeach;
		else:
			return $html->data=-1;
		endif;
			
		echo json_encode($html);
	}	
	public function seguridad(){
		if(!isset($_SESSION['usuario'])):
			header('Location: index.php');

		else:
			//echo 'sesion Activa';
		endif;

	}
	public function logout(){
		session_name("onlyone");
		session_start();
        session_unset();
        session_destroy();
        header("Location: index.php");
	}

    public function dashboard() {
		require_once 'view/header.php';
        require_once 'view/dashboard.php';
        require_once 'view/footer.php';
    }

    public function bancos() {
		require_once 'view/header.php';
		$this->seguridad();
        $this->require_safe('view/view.bancos.php');
        require_once 'view/footer.php';
	}

	public function movimientos() {
        session_name("onlyone");
		session_start();
		$this->sc=$this->model->totalSaldoCuentas($_SESSION['usuario']);
        require_once 'view/header.php';
        $this->require_safe('view/view.movimientos.php');
        require_once 'view/footer.php';
        echo '<script> tablaMovimiento();</script>';
    } 
    public function reportes() {
		require_once 'view/header.php';
		$this->seguridad();
       	$this->require_safe('view/reportes.php');
		require_once 'view/footer.php';
    }

    public function ingresos() {
		require_once 'view/header.php';
		$this->seguridad();
		$this->require_safe('view/view.ingreso.php');
		require_once 'view/footer.php';
		echo '<script> ingresoEgreso();</script>';
	}
	public function egresos() {
		require_once 'view/header.php';
		$this->seguridad();
		$this->require_safe('view/view.ingreso.php');
		require_once 'view/footer.php';
		echo '<script> ingresoEgreso();</script>';
	}

    public function ObtenerGeneral() {
        $data="";
        $tipo= $_REQUEST['tipo'];
        if (isset($_REQUEST['ID'])) {
            $data= $this->model->listarMaestro($_REQUEST['ID']);
        }

        require_once 'view/maestros/formMaestros.php';
    }

    public function datosGrafica(){
		session_name("onlyone");
		session_start();
        $datos = $this->model->datosGraficos($_SESSION['usuario']);
		echo($datos);
    }

    public function ingreso() {
        $array = $this->model->ingresosCSV();
        echo '{ "data":' . $array . '}';
	}

	public function egreso() {
		$array = $this->model->egresosCSV();
        echo '{ "data":' . $array . '}';
    }

    public function saldos() {
		require_once 'view/header.php';
		$this->seguridad();
		require_once 'view/view.saldo.php';
		require_once 'view/footer.php';
		echo '<script> posiconConsolidada();</script>';
		}
	public function detalleMovimiento(){
    	sleep(3);
    	$array = $this->model->detalleMovimientos($_REQUEST['idMovimiento']);
    	$sub = $this->model->listarSubCategoria($array[0]['idcategoria']);
    	$fech =explode(' ', $array[0]['fechmovimiento']);
    	$fecha=explode('-', $fech[0]);
	    $html="";
        $html.='
        <table id="tablaDetalleMovimiento" class="table table-striped table-bordered dt-responsive nowrap text-center" style="width:100%">
        <input type="hidden" name="idMovimiento" id="idMovimiento" value="'.$array[0]['idmovimiento'].'">
        <thead>
            <tr>
                <th colspan="2" class="text-center"> Detalle </th>
            </tr>
        </thead>
        <tbody>
        <tr>
            <td class="letrastitulo">
                Banco
            </td>
            <td class="alert alert-light" style="color:black;">
                '.$array[0]['nombrebanco'].'
            </td>
          </tr>

         <tr>
            <td class="letrastitulo">
                Numero de Cuenta
            </td>
            <td class="alert alert-light" style="color:black;">
                '.$array[0]['numerocuenta'].'
            </td>
          </tr>
         <tr>
            <td class="letrastitulo">
                Categoria
            </td>
            <td class="alert alert-light" style="color:black;">
                '.$array[0]['titulocategoria'].'
            </td>
          </tr>
          <tr>
            <td class="letrastitulo">
                Subcategoria
            </td>
             <td class="alert alert-light" style="color:black;">
                <select class="custom-select form-control" id="subCategoria" name="subCategoria">';
                	foreach ($sub as $r) {
                		if($r['id']==$array[0]['idsubcategoria']):
        $html.=            '<option value="'.$r['id'].'" selected>'.ucwords($r['titulo']).'</option>';
                		else:
        $html.=            '<option value="'.$r['id'].'">'.ucwords($r['titulo']).'</option>';
                		endif;
					}
		$html.='
				</select>
            </td>
          </tr>
          <tr>
            <td class="letrastitulo">
                Nota
            </td>
             <td class="alert alert-light" style="color:black;">
            	<input type="text" class="form-control" id="notaSub" name="notaSub" onkeypress="return letraNumero(event)" placeholder="Nota de la compra" value="'.$array[0]['nota'].'">
            </td>
          </tr>
          <tr>
            <td class="letrastitulo">
              Descripción
            </td>
             <td class="alert alert-light" style="color:black;">
                '.$array[0]['descripcionmovimiento'].'
            </td>
          </tr>
          <tr>
            <td class="letrastitulo">
              Referencia
            </td>
             <td class="alert alert-light" style="color:black;">
                 '.$array[0]['referenciamovimiento'].'
            </td>
          </tr>
          <tr>
            <td class="letrastitulo">
              Monto
            </td>
             <td class="alert alert-light" style="color:black;">
                '.number_format($array[0]['montomovimiento'], 2,',','.').'
            </td>
          </tr>
          <tr>
            <td class="letrastitulo">
              Fecha Movimiento
            </td>
             <td class="alert alert-light" style="color:black;">
                '.$fecha[2].'/'.$fecha[1].'/'.$fecha[0].'
            </td>
          </tr>
          </tbody>
				    </table>
        ';
    	echo $html;
  	}

  	public function editarMovimiento(){
  		$data =$this->model->editarMovimiento($_REQUEST['idMovimiento'], $_REQUEST['subCategoria'], $_REQUEST['notaSub']);

  		if($data>0):
  			echo '<span style="height> <i class="fas fa-paper-plane" style="color: green;"></i> Actualización Exitosa</span>';
  		elseif($data==-2):
  			echo '<span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Este movimiento no se encuentra en nuestro sistema</span>';
  		endif;

  	}
    public function buscarCuenta(){
    	sleep(3);
    	$banco="";
    	$data =$this->modelBancoCuenta->buscarCuenta($_REQUEST['idCuenta']);
    	$banco=$this->model->cargarBancos();

    	echo json_encode($data).'#'.json_encode($banco);

    }

    public function cargarMovimientos() {
        $banco = strtolower(trim($_REQUEST['banco']));
        $tipo = strtolower(trim($_REQUEST['tipo']));
        $categoria = strtolower(trim($_REQUEST['categoria']));
        $subCategoria = strtolower(trim($_REQUEST['subCategoria']));
        $datos=[];
        if ($banco!='todo' and $banco!='banesco' and $banco!='provincial' and $banco!='mercantil' and $banco!='venezuela' and $tipo!='todo' and $tipo!='in' and $tipo!='nd' and $tipo!='nc' and $categoria!= 'todo' and $categoria!= 'egreso' and $categoria!= 'ingreso' and $categoria!= 'gasto' and $categoria!= 'oficina' and $categoria!= 'representación' and $categoria!= 'representacion' and $categoria!= 'servicio' and $categoria!= 'ventas' and $categoria!= 'otros' and $subCategoria!= 'todo' and $subCategoria!= 'aquiler' and $subCategoria!= 'comidas' and $subCategoria!= 'comisiones' and $subCategoria!= 'compras' and $subCategoria!= 'consultoria' and $subCategoria!= 'contrato' and $subCategoria!= 'desarrollo' and $subCategoria!= 'internet' and $subCategoria!= 'intereses' and $subCategoria!= 'nomina' and $subCategoria!= 'papeleria' and $subCategoria!= 'otros'):
            $datos= array(
                'fecha' => '',
                'cuenta' => '',
                'tipo' => '',
                'descripcion' => 'Error los datos a Buscar sin incorrecto',
                'referencia' => '',
                'monto' => '',
                'categoria' => '',
                'sub-categoria' => ''
            );
            array_push($dato,$datos);
        else:
            $datos = $this->model->buscarMovimientosCSV($banco, $tipo, $categoria, $subCategoria);
        endif;
        echo '{ "data":' . $datos . '}';
    }

    public function dataTablaMovimiento() {
		session_name("onlyone");
		session_start();
		$data = $this->model->cargarMovimientos($_SESSION['usuario']);
        echo '{ "data":' . $data . '}';
	}

	public function cargarcsv(){
		require_once 'view/header.php';
		$this->seguridad();
		$this->res=$this->model->bancos->listaBancosUsuario($_SESSION['usuario']);
        $this->require_safe('view/view.cargaCSV.php');
        require_once 'view/footer.php';
	}
	
	public function cargarCSVPlus(){
		require_once 'view/header.php';
		$this->seguridad();
		$this->res=$this->model->bancos->listaBancosUsuario($_SESSION['usuario']);
		$this->require_safe('view/view.cargaCSVPLUS.php');
		require_once 'view/footer.php';
	}
	public function cargarCSVSubir(){
		session_name("onlyone");
		session_start();
		$this->res=$this->model->BuscarBancoId($_REQUEST['cuenta']);
		if ($_FILES['csv']['error'] == 0 and $_REQUEST['cuenta']!="" and  $this->res!=-1) {
			$querry="";
			$querry2="";
			$url='csv/'.$_SESSION['usuario'].'.csv';
			$moverCSV = copy ($_FILES['csv']['tmp_name'], 'csv/'.$_SESSION['usuario'].'.csv');//deberia validar si se copio
			$querry.="insert into bancos.movimientos (codigo,referencia,referencia_2,fecha,monto,divisa,tipo,operacion,descripcion,cuenta,usuario) values ";
			switch($this->res['banco']){
				case 1://banco mercanti
					$mov=json_decode($this->model->cargarMovimientosCSVMercantil('csv/'.$_SESSION['usuario'].'.csv'));
					
					for ($i=0; $i <count($mov); $i++):
							if(floatval($mov[$i]->monto)>=floatval(0.00)):
								$mov[$i]->tipo=1;
								$subC[]=19;
							else:
								$mov[$i]->tipo=2;
								$subC[]=22;
							endif;
							//$fecha = date("d-m-Y", strtotime($mov[$i]->fecha));
							$tmp = explode('/',$mov[$i]->fecha);
							if (count($tmp) < 1):
								$tmp = explode('-',$mov[$i]->fecha);
							endif;
							$fecha = $tmp[2] . "-" . $tmp[1] . "-" . $tmp[0];
							$querry.= "('" . $mov[$i]->referencia . "','" . $mov[$i]->referencia . "','" . $mov[$i]->referencia_2 . "','" . $fecha . "'," . floatval($mov[$i]->monto). "," . "1" . ",
								" . $mov[$i]->tipo . ",'','" . $mov[$i]->descripcion . "'," . $_REQUEST["cuenta"] . "," . $_SESSION['usuario'] . ")";
							$querry.=",";
					endfor;
					$querry=trim($querry, ',');
					break;
				case 2://banco banesco
					$mov=json_decode($this->model->cargarMovimientosCSVBanesco('csv/'.$_SESSION['usuario'].'.csv'));
						for ($i = 0; $i < count($mov); $i++) {
							//print_r($movimientos[$i]);
								if(floatval($mov[$i]->monto) >=floatval(0.00)):
									$mov[$i]->tipo = 1;
									$subC[]=19;
								else:
									$mov[$i]->tipo = 2;
									$subC[]=22;
								endif;
								$tmp = explode('/',$mov[$i]->fecha);
								if (count($tmp) < 1):
									$tmp = explode('-',$mov[$i]->fecha);
								endif;
								$fecha = $tmp[2] . "-" . $tmp[1] . "-" . $tmp[0];
								$querry.="('".$mov[$i]->referencia."','".$mov[$i]->referencia."','" . $mov[$i]->referencia_2 . "','".$fecha."',".floatval($mov[$i]->monto).","."1".",
									".$mov[$i]->tipo.",'"."operacion"."','".$mov[$i]->descripcion."',".$_REQUEST["cuenta"].",".$_SESSION['usuario'].")";
								if(($i+1)<count($mov)):
									$querry.=",";
								endif;
							}
				break;
				case 3://banco bnc
					$mov=json_decode($this->model->cargarCSVBNC('csv/'.$_SESSION['usuario'].'.csv'));
						for ($i = 0; $i < count($mov); $i++) {
							//print_r($movimientos[$i]);
							if(floatval($mov[$i]->monto) >=floatval(0.00)):
									$mov[$i]->tipo = 1;
									$subC[]=19;
								else:
									$mov[$i]->tipo = 2;
									$subC[]=22;
								endif;
								$tmp = explode('/',$mov[$i]->fecha);
								if (count($tmp) < 1):
									$tmp = explode('-',$mov[$i]->fecha);
								endif;
								$fecha = $tmp[2] . "-" . $tmp[1] . "-" . $tmp[0];
								$querry.="('".$mov[$i]->referencia."','".$mov[$i]->referencia."','" . $mov[$i]->referencia_2 . "','".$fecha."',".floatval($mov[$i]->monto).","."1".",
									".$mov[$i]->tipo.",'"."operacion"."','".$mov[$i]->descripcion."',".$_REQUEST["cuenta"].",".$_SESSION['usuario'].")";
								if(($i+1)<count($mov)):
									$querry.=",";
								endif;
							}
				break;
				case 4://banco bod
				$mov=json_decode($this->model->cargarCSVBOD('csv/'.$_SESSION['usuario'].'.csv'));
					for ($i = 0; $i < count($mov); $i++) {
						//print_r($movimientos[$i]);
						if(floatval($mov[$i]->monto) >=floatval(0.00)):
								$mov[$i]->tipo = 1;
								$subC[]=19;
							else:
								$mov[$i]->tipo = 2;
								$subC[]=22;
							endif;
							$tmp = explode('/',$mov[$i]->fecha);
							if (count($tmp) < 1):
								$tmp = explode('-',$mov[$i]->fecha);
							endif;
							$fecha = $tmp[2] . "-" . $tmp[1] . "-" . $tmp[0];
							$querry.="('".$mov[$i]->referencia."','".$mov[$i]->referencia."','" . $mov[$i]->referencia_2 . "','".$fecha."',".floatval($mov[$i]->monto).","."1".",
								".$mov[$i]->tipo.",'"."operacion"."','".$mov[$i]->descripcion."',".$_REQUEST["cuenta"].",".$_SESSION['usuario'].")";
							if(($i+1)<count($mov)):
								$querry.=",";
							endif;
						}
			break;
				default:
					echo '<div class="alert alert-danger text-center">Ha Ocurrido un Error aqui</div>';die();
				break;
			}
			$querry.="ON CONFLICT (referencia,usuario,fecha,cuenta,monto) 
			DO NOTHING returning movimientos.id ;";
			$i=0;
			$this->res=$this->model->movimientos->insertarMovimiento($querry);
			$r=pg_fetch_assoc($this->res);
			if(pg_affected_rows($this->res)>0):
					echo '<div class="alert alert-success text-center">Documento Importado -Total de registros '.pg_affected_rows($this->res).' </div>';
					$querry2.="insert into bancos.movimientos_info (id,categoria,subcategoria,nota,estatus,activo) values";
						foreach(pg_fetch_all($this->res) as $row ){
							$querry2.= "('" . $row['id'] . "','" . $mov[$i]->tipo . "','" . $subC[$i] . "',''," . 1 . ",true)";
							$querry2.=",";
							$i++;
						}
						$querry2=trim($querry2, ',').';';
						$this->res=$this->model->movimientos->insertarMovimiento($querry2);
						$this->model->actualizarSaldo($r['id'],$row['id']);
						if(pg_affected_rows($this->res)>0):
							echo '<div class="alert alert-success text-center">Info Movimientos Insertado '.pg_affected_rows($this->res).' </div>';
						else:
							echo '<div class="alert alert-danger text-center">Ha Ocurrido un Error al insertar info movimientos</div>';
						endif;

			else:
				echo '<div class="alert alert-warning text-center">No se Cargaron movimientos</div>';
			endif;

		}else{
			echo '<div class="alert alert-danger text-center">Debe Selecionar un Documento a Importar - Faltan Datos - Banco No Valido</div>';
		}
	}
	public function cargarCSVSubir2(){
		session_name("onlyone");
		session_start();
		for ($j=0; $j < count($_FILES['csv']['name']); $j++) { 
			if ($_FILES['csv']['error'][$j] == 0 ){
				$url='csv/'.$_SESSION['usuario'].'.txt';     
				switch ($_FILES['csv']['type'][$j]) {	
						case 'text/plain':
						echo '<div class="col-md">';
							$copy=$this->CargarFile($j);
							if($copy==true):
								$cabecera = json_decode($this->model->CargarCSV($url));//debo validar ante de manra a obtener datos
								$data1   = $this->obtenerDatos($cabecera,$url,$_SESSION['usuario'],$_FILES['csv']['name'][$j]);
								if($data1!=-1):
										$data     = $this->prepararImportacion($data1,false);
										$res=$this->model->movimientos->insertarMovimiento($data);
										$res=$this->resultadoImportacion($res,$data1);
								endif;
							else:
								echo '<div class="alert alert-danger text-center">Ha ocurrido un error al cargar el archivo al servidor</div>';
							endif;
							echo '</div>';
							break;

						case 'application/octet-stream':
						echo '<div class="col-md">';
						$copy=$this->CargarFile($j);
						if($copy==true):
							$cabecera = json_decode($this->model->CargarCSV($url));//debo validar ante de manra a obtener datos
							$data1   = $this->obtenerDatos($cabecera,$url,$_SESSION['usuario'],$_FILES['csv']['name'][$j]);
							if($data1!=-1):
									$data  = $this->prepararImportacion($data1,true);
									$res=$this->model->movimientos->insertarMovimiento($data);
									$res=$this->resultadoImportacion($res,$data1);
							endif;
						else:
							echo '<div class="alert alert-danger text-center">Ha ocurrido un error al cargar el archivo al servidor</div>';
						endif;
						echo '</div>';
						break;
							case 'text/csv':
							echo '<div class="col-md">';
							$copy=$this->CargarFile($j);
							if($copy==true):
								$cabecera = json_decode($this->model->CargarCSV($url));//debo validar ante de manra a obtener datos
								$data1   = $this->obtenerDatos($cabecera,$url,$_SESSION['usuario'],$_FILES['csv']['name'][$j]);
								if($data1!=-1):
										$data     = $this->prepararImportacion($data1,false);
										$res=$this->model->movimientos->insertarMovimiento($data);
										$res=$this->resultadoImportacion($res,$data1);
								endif;
							else:
								echo '<div class="alert alert-danger text-center">Ha ocurrido un error al cargar el archivo al servidor</div>';
							endif;
							echo '</div">';
							break;
						default:
						echo '<div class="col-md">';
						echo '<div class="alert alert-danger text-center">Formato No Valido</div>';
						echo '</div>';
							break;
				}
			}else{
				echo '<div class="alert alert-danger text-center">Debe Selecionar un Documento a Importar</div>';
			}
		}
	}
	private function resultadoImportacion($res,$mov){
					$i=0;
					$query="";
					if(pg_affected_rows($res)>0):
						echo '<div class="alert alert-success text-center">Documento Importado -Total de registros '.pg_affected_rows($res).' </div>';
							$query.="insert into bancos.movimientos_info (id,categoria,subcategoria,nota,estatus,activo) values";
								while ($row=pg_fetch_assoc($res)){
									if($mov[$i]->monto > 0):
											$mov[$i]->tipo = 1;
											$mov[$i]->subC=19;
									else:
											$mov[$i]->tipo = 2;
											$mov[$i]->subC=22;
									endif;
									$mov[$i]->id=$row['id'];
									$query.= "('" . $row['id'] . "','" . $mov[$i]->tipo . "','" . $mov[$i]->subC. "',''," . 1 . ",true)";
									$query.=",";
									$i++;
								}
								$query=trim($query, ',').';';
								$res=pg_fetch_all($res);
								$p=reset($res);
								$u=end($res); 
								$res=$this->model->movimientos->insertarMovimiento($query);
								if(pg_affected_rows($res)>0):
									echo '<div class="alert alert-success text-center">Info Movimientos Insertado '.pg_affected_rows($res).' </div>';
									$res=$this->model->actualizarSaldo($p['id'],$u['id']);
									if($res==true):
										echo '<div class="alert alert-success text-center">Saldo Actualizado</div>';
									else:
										echo '<div class="alert alert-danger text-center">Ha ocurrido un error al actualizar Saldo</div>';
									endif;
								else:
									echo '<div class="alert alert-danger text-center">Ha Ocurrido un Error al insertar info movimientos</div>';
									return -1;
								endif;

				else:
					echo '<div class="alert alert-warning text-center">No se Cargaron movimientos</div>';
					return -1;
				endif;

	}	
	private function prepararImportacion($mov,$t){
		$query="";
		$query.="insert into bancos.movimientos (codigo,referencia,fecha,monto,divisa,tipo,operacion,descripcion,cuenta,usuario) values ";
		for ($i = 0; $i < count($mov); $i++) {
				if($mov[$i]->monto > 0):
					$mov[$i]->tipo = 1;
				else:
					$mov[$i]->tipo = 2;
				endif;
							if($t==true):
								$tmp[0] = substr($mov[$i]->fecha, 0,4); 
								$tmp[1] = substr($mov[$i]->fecha, 4,2); 
								$tmp[2] = substr($mov[$i]->fecha, 6,2); 
								$fecha = $tmp[0] . "-" . $tmp[1] . "-" . $tmp[2];
							else:
							$tmp = explode('/',$mov[$i]->fecha);
							if (count($tmp) < 1):
								$tmp = explode('-',$mov[$i]->fecha);
							endif;
							$fecha = $tmp[2] . "-" . $tmp[1] . "-" . $tmp[0];
							endif;
				$query.="('".$mov[$i]->referencia."','".$mov[$i]->referencia."','".$fecha."',".floatval($mov[$i]->monto).","."1".",
					".$mov[$i]->tipo.",'"."operacion"."','".$mov[$i]->descripcion."',".$this->cuenta.",".$_SESSION['usuario'].")";
				if(($i+1)<count($mov)):
					$query.=",";
				endif;
			}
			$query.=" ON CONFLICT (referencia,usuario,fecha) 
			DO NOTHING returning movimientos.id;";
			return $query;
	}
	private function obtenerDatos($c,$url,$id,$ar){
		$c=substr($c, 0, 4); 
		$res=$this->model->identificar_banco($c); 
			if($res==-1):
				echo '<div class="alert alert-danger text-center">Error al Indentficar Banco Archivo '.$ar.'</div>';
				return -1;
			else:
				$res=$this->importarcuenta($res['id_banco'],$url,$id,$ar);
				return $res;
			endif;
	}
	private function importarcuenta($t,$url,$id,$archivo){
		switch ($t) {
			case 1:
			$cabecera = json_decode($this->model->CargarCSV3($url));
			$numero=$cabecera[0];
				break;
			case 2:
				$cabecera = json_decode($this->model->CargarCSV($url));
				$cabecera =explode(":",$cabecera);
				$numero=str_replace( "-" , "", $cabecera[1]);
				break;
			case 3:
				$cabecera = json_decode($this->model->CargarCSV($url));
				$cabecera =explode("@",$cabecera);
				$numero=$cabecera[0];
				break;
			case 4:
				$cabecera = json_decode($this->model->CargarCSV2($url));
				$numero =explode("    ",$cabecera[0]);
				$numero=$numero[21];
				break;
			default:
			echo '<div class="alert alert-danger text-center">Error al Indentficar Banco</div>';
			return -1;
        break;
		}
		if($numero!=null):
			if($t==2 or $t==3):
					$res=$this->model->cuentaxnumero(trim($numero),$id);
						if($res!=-1):
							echo '<div class="alert alert-info text-center">La cuenta es Valida '.$numero.' - Archivo '.$archivo.' </div>';
							$carga=$this->identificarFucionCSV($url,$res['banco']);
							$this->cuenta=$res['id'];
							return $carga;
						else:
							echo '<div class="alert alert-danger text-center">La cuenta:'.$numero.' no esta afiliada al usuario - Archivo '.$archivo.' </div>';
							return -1;
						endif;
			elseif($t==1):
				$numero = substr($numero, -12); 
				$res=$this->model->cuentaxnumeromerc(trim($numero),$id);
					if($res!=-1):
						echo '<div class="alert alert-info text-center">La cuenta es Valida '.$numero.' - Archivo '.$archivo.' </div>';
					 $carga=$this->identificarFucionCSV($url,$res['banco']);
					 $this->cuenta=$res['id'];
					 return $carga;
					else:
						echo '<div class="alert alert-danger text-center">La cuenta:'.$numero.' no esta afiliada al usuario - Archivo '.$archivo.' </div>';
						return -1;
					endif;
			elseif($t==4):	
					$res=$this->model->cuentaxnumerobod(trim($numero),$id);
					if($res!=-1):
						echo '<div class="alert alert-info text-center">La cuenta es Valida '.$numero.' - Archivo '.$archivo.' </div>';
					 $carga=$this->identificarFucionCSV($url,$res['banco']);
					 $this->cuenta=$res['id'];
					 return $carga;
					else:
						echo '<div class="alert alert-danger text-center">La cuenta:'.$numero.' no esta afiliada al usuario - Archivo '.$archivo.' </div>';
						return -1;
					endif;
			else:
				echo '<div class="alert alert-danger text-center">Error al Indentficar Banco - Archivo '.$archivo.'</div>';
				return -1;
			endif;
		else:
			echo '<div class="alert alert-danger text-center">Error al Indentficar Banco - Archivo '.$archivo.'</div>';
			return -1;
		endif;
	}
	private function identificarFucionCSV($url,$t){
		switch ($t) {
			case 1:
			$movimientos = json_decode($this->model->cargarCSVMER($url));
			//print_r($movimientos);
			return $this->especialMercantil($movimientos);
				break;
			case 2:
				$movimientos = json_decode($this->model->cargarCSVBanesco($url));
				return $movimientos;
				break;
			case 3:
				$movimientos = json_decode($this->model->cargarCSVBNC($url));
				return $movimientos;
				break;
			case 4:
				$movimientos = json_decode($this->model->cargarCSVBOD($url));
				return $movimientos;
				break;
			default:
			echo '<div class="alert alert-danger text-center">Error al Indentficar Funcion CSV</div>';die();
				break;
		}
	}
	private function especialMercantil($mov){
		$i=0;
		foreach($mov as $row):
			if(trim($row->descripcion)=='SALDO FINAL' OR trim($row->descripcion)=='SALDO INICIAL'):
				unset($mov[$i]);
			endif;
			$i++;
		endforeach;
		sort($mov);
		return $mov;
	}
	private function CargarFile($j){
		$copy= copy ($_FILES['csv']['tmp_name'][$j], 'csv/'.$_SESSION['usuario'].'.txt');//deberia validar si se copio
		return $copy;
	}
	public function cargarCuentas(){
			session_name("onlyone");
			session_start();
				$data =$this->modelBancoCuenta->consultarCuenta($_SESSION['usuario']);

				for ($i=0; $i <count($data) ; $i++) {
					$data[$i]['saldo'] = number_format($data[$i]['saldo'], 2,',','.');
				}

				echo '{ "data":'.json_encode($data).'}';
	}
	public function datosCuenta(){
		session_name("onlyone");
		session_start();
					if(empty($_REQUEST['tipoCuenta']) or empty($_REQUEST['montoCuenta']) or empty($_REQUEST['banco']) or empty($_REQUEST['numCuenta']) or empty($_REQUEST['divisa']) or empty($_REQUEST['codigoB']) ):
						echo '<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Faltan Datos</span></div>';
					else:
						if(intval($_REQUEST['numCuenta'])!=0):	
							$data=$this->modelBancoCuenta->iniciarVariable($_REQUEST['tipoCuenta'],$_REQUEST['montoCuenta'],$_REQUEST['banco'],str_replace("-", "", $_REQUEST['numCuenta']),$_REQUEST['codigoB'],$_REQUEST['divisa'],$_SESSION['usuario']);
							$resp=$this->modelBancoCuenta->registrarCuenta();
							if($resp > 0):
								echo '<div class="alert alert-success text-center msj_margen" ><span style="height> <i class="fas fa-paper-plane" style="color: green;"></i> Registro Enviado</span></div>';
								echo '
								<script>
								cargarCuenta();
								setTimeout(function() {
									$(".productos").modal("hide");
									LimpiarFC();
								}, 3000);
								</script>';
							elseif($resp ==-1 ):
								echo '<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Registro Rechazado</span></div>';
							elseif($resp == -2):
								echo '<div class="alert alert-warning text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Esta cuenta se encuentra Registrada</span></div>';
							endif;
						else:
							echo '<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Cuenta no valida </span></div>';
						endif;
					endif;
	}
	public function ModificarCuenta(){
		session_name("onlyone");
		session_start();
					if(empty($_REQUEST['tipoCuentaE']) or empty($_REQUEST['montoCuentae'])  or empty($_REQUEST['id']) or empty($_REQUEST['bancoe']) or empty($_REQUEST['numCuentae']) or empty($_REQUEST['divisae']) or empty($_REQUEST['codigoBe']) ):
						echo '<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Faltan Datos</span></div>';
					else:
						$monto=str_replace(".", "",$_REQUEST['montoCuentae']);
						$data=$this->modelBancoCuenta->iniciarVariable($_REQUEST['tipoCuentaE'], str_replace(",",".",$monto),$_REQUEST['bancoe'],str_replace("-", "", $_REQUEST['numCuentae']),$_REQUEST['codigoBe'],$_REQUEST['divisae'],$_SESSION['usuario']);
						$resp=$this->modelBancoCuenta->editarCuenta($_REQUEST['id']);
						if($resp > 0):
							echo '<div class="alert alert-success text-center msj_margen" ><span style="height> <i class="fas fa-paper-plane" style="color: green;"></i> Cuenta Modificada</span></div>';
							echo '
							<script>
							cargarCuenta();
							setTimeout(function() {
								$(".editarCuenta").modal("hide");
								LimpiarFC();
							}, 3000);
							</script>';
						elseif($resp ==-1 ):
							echo '<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Actualizacion Rechazado</span></div>';
						elseif($resp == -2):
							echo '<div class="alert alert-warning text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Esta cuenta se encuentra Registrada</span></div>';
						endif;
					endif;
	}

	public function modificarProductos(){
		$data=new \stdClass();
		if(empty($_REQUEST['id'])){
			$data->resp=-1;
		}else{
			$res=$this->model->BuscarCuentasDetalle($_REQUEST['id']);
			if($res==-1):
				$data->resp=-1;
			else:
				$data->resp=1;
				$data->p="";
				$data->b="";
				$data->d="";
				$resc=$this->model->BuscarProductos();
					if($res!=1):
						foreach ($resc as $r) {
							$data->p.= $r['id'] ==  $res[0]['tipo'] ? '<option value="'.$r['id'].'" selected >'.ucwords($r['nombre']).'</option>' : '<option value="'.$r['id'].'">'.ucwords($r['nombre']).'</option>' ;
						}
					else:
						$data->resp=-3;
					endif;
					$resc=$this->model->cargarBancosTipo($res[0]['tipo_bancos']);
					if($res!=1):
						foreach ($resc as $r) {
							$data->b.=$r['id'] ==  $res[0]['banco'] ? '<option value="'.$r['id'].'" data-cod="'.$r['codigo'].'" selected>'.ucwords($r['razon_comercial']).'</option>':'<option value="'.$r['id'].'" data-cod="'.$r['codigo'].'">'.ucwords($r['razon_comercial']).'</option>';
						}
					else:
						$data->resp=-3;
					endif;
					$resc=$this->model->cargarDivisaTipo($res[0]['tipo_divisa']);
					if($res!=1):
						foreach ($resc as $r) {
							$data->d.= $r['id'] ==  $res[0]['divisa'] ? '<option value="'.$r['id'].'" data-cod="'.$r['simbolo'].'" selected>'.ucwords($r['nombre']).'</option>':'<option value="'.$r['id'].'" data-cod="'.$r['simbolo'].'">'.ucwords($r['nombre']).'</option>';
						}
					else:
						$data->resp=-3;
					endif;
					$data->n=$res[0]['cuentareal'];
					$data->s=number_format(floatval($res[0]['saldo']), 2,',','.');
			endif;
		}
		echo (json_encode($data));
	}
}

?>