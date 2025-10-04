<?php
require_once("classes/classes.server.php");
require_once("classes/classes.data.php");
require_once("classes/classes.app.php");
require_once("classes/classes.efectivo.php");
require_once("classes/classes.apppagos.php");

class App_Model {
    public $idUsuario;
    public $usuario;
    public $bd;
    public $bancos;
    public $cuentas;
    public $movimientos;
    protected $colUsuarios;
    public $resportes;
    public $apppagos;

    public function __construct($userObj = null) {
        //print "Constructing " . __CLASS__ . "\n";.
        if ($userObj != null) {
            $this->idUsuario = $userObj;
            //$this->usuario = $this->usuario->id();
            }
        $this->bd = new Data();
        $this->bancos = new Bancos();
        $this->cuentas = new Cuentas();
        $this->movimientos = new Movimientos();
        $this->colUsuarios = "usuarios";
        $this->reportes = new Reportes_Test();
        $this->apppagos = new Apppagos();
        /*
        $this->colBancos = "bancos";
        $this->colCuentas = "cuentas";
        $this->colMovs = "movimientos";
        $this->colMovs_Info = "movimientos_info"
        */
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
    }
    public function cuentaUsuario($id) {
        $query = "SELECT * FROM bancos.cuentas";
        $query .= " WHERE usuario=".$id;
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_assoc($res);

        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function datos($id) {
        $query = "SELECT * FROM bancos.cuentas";
        $query .= " WHERE usuario=".$id;
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_assoc($res);

        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function cuentaxnumero($numero,$id) {
        $query = "SELECT * FROM bancos.cuentas";
        $query .= " WHERE numero=trim('".$numero."') and usuario=".$id."";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_assoc($res);
        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function cuentaxnumerobod($numero,$id) {
        $query = "SELECT * FROM bancos.v_bancosbod";
        $query .= " WHERE codigo=trim('".$numero."') and usuario=".$id."";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_assoc($res);
        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function cuentaxnumeromerc($numero,$id) {
        $query = "SELECT * FROM bancos.v_bancosmercantil";
        $query .= " WHERE codigo=trim('".$numero."') and usuario=".$id."";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_assoc($res);
        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function identificar_banco($d) {
        $query = "SELECT * FROM maestros.identificar_banco";
        $query .= " WHERE descripcion="."'$d'";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_assoc($res);

        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function cargarMovimientos($id){   // lcdo Erick Brito
        $query= "SELECT * FROM bancos.v_usuariomovimiento";
        $query.= " WHERE idusuario=".intval($id);
        $query.= " ORDER BY fechmovimiento DESC";
        $resp =$this->accionesBD($query);
        if (pg_num_rows($resp) > 0) {
            $row=pg_fetch_all($resp);
        } else {
            $row = [];
        }
       for ($i=0; $i <count($row) ; $i++) {
                $row[$i]['montomovimiento'] = number_format($row[$i]['montomovimiento'], 2,',','.');
            }
        return json_encode($row);
    }
    public function detalleMovimientos($id){   // lcdo Erick Brito
        $query= "SELECT * FROM bancos.v_usuariomovimiento";
        $query.= " WHERE idmovimiento=".intval($id);
        $resp =$this->accionesBD($query);
        if (pg_num_rows($resp) > 0) {
            $row=pg_fetch_all($resp);
        } else {
            $row = [];
        }
        return $row;
    }

    public function listarSubCategoria($id){
        $query= "SELECT * FROM bancos.subcategorias where categoria=".$id;
        $query.= " order by codigo";
        $resp =$this->accionesBD($query);
        if (pg_num_rows($resp) > 0) {
            $row=pg_fetch_all($resp);
        } else {
            $row = [];
        }
        return $row;
    }

    public function editarMovimiento($idMovimiento,$idSub,$nota){
        $query= "SELECT * FROM bancos.v_usuariomovimiento";
        $query.= " WHERE idmovimiento=".intval($idMovimiento);
        $resp =$this->accionesBD($query);
        if (pg_num_rows($resp) > 0) {
            $query= "update bancos.movimientos_info set
                subcategoria= '".$idSub."',
                nota = '".$nota."'
                where id =".$idMovimiento;
            $res =$this->accionesBD($query);
            if($res > 0):
                return 1;
            else:
                return -1;
            endif;
        } else {
            return -2;
        }
    }

    public function BuscarBancoId($id) {
        $query = "SELECT * FROM bancos.cuentas";
        $query .= " WHERE id=".$id;
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_assoc($res);

        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function BuscarProductos() {
        $query = "select * from maestros.productos";
        $query .= " WHERE activo='true'";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_all($res);

        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function actualizarSaldo($i,$f) {
        $query = "update bancos.cuentas set saldo=saldo+(select sum(monto) from bancos.movimientos where id between '$i' and  '$f'), fecha_saldo=(select max(fecha)  from bancos.movimientos where id between '$i' and  '$f')";
        $query .= " WHERE id=(select cuenta from bancos.movimientos where id=$f)";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        return $res;
    }
    public function BuscarCuentasDetalle($id) {
        $query = "select bc.id,bc.referencia,SUBSTRING( bc.referencia, 5, 19) as cuentaReal,bc.divisa,bc.tipo,bc.banco,bc.saldo,(select tipo from bancos.bancos  where id=bc.banco) as tipo_bancos, (select tipo from maestros.divisas  where id=bc.divisa) as tipo_divisa from bancos.cuentas bc";
        $query .= " WHERE bc.id=".$id."";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $ret=pg_fetch_all($res);

        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function accionesBD($query) {
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        return $res;
    }
    public function cargarBancosTipo($id){   // lcdo Erick Brito
        $query= "SELECT * FROM bancos.bancos";
        $query.= " where tipo=".$id;
        $resp =$this->accionesBD($query);

        if (pg_num_rows($resp) > 0) {
            $row=pg_fetch_all($resp);
        } else {
            $row = -1;
        }
        return $row;
    }
    public function cargarDivisaTipo($id){   // lcdo Erick Brito
        $query= "SELECT * FROM maestros.divisas";
        $query.= " where tipo='".$id."'";
        $resp =$this->accionesBD($query);

        if (pg_num_rows($resp) > 0) {
            $row=pg_fetch_all($resp);
        } else {
            $row = -1;
        }
        return $row;
    }
/*onlyone conciliacion ***/
    public function generarConciliacionReporte($empresa,$total_c,$total_nc,$total_ncm){   
        $query="INSERT INTO conciliacion.conciliacion_reporte (usuario,total_c,total_nc,total_ncm) values (".$empresa.",".$total_c.",".$total_nc.",".$total_ncm.") RETURNING id";
        $res =$this->accionesBD($query);
        return $res;
    }
    public function insertarConciliacionReporte($empresa,$n_reporte,$n_pago){   
        $query="INSERT INTO conciliacion.conciliacion_reportepago (id_reporte,id_pago,usuario) values (".$n_reporte.",".$n_pago.",".$empresa.") RETURNING id";
        $res =$this->accionesBD($query);
        return pg_affected_rows($res);
    }
      
    public function consultarMovimiento($id){   // lcdo Erick Brito

        $query= "SELECT (select razon_social from bancos.bancos where id=bc.banco),bc.referencia as cuenta,bm.fecha,bm.fecha_creacion,bm.referencia,bm.descripcion,bm.monto FROM bancos.movimientos bm  inner join bancos.cuentas bc  on bm.cuenta=bc.id where bm.id=$id";
        $resp =$this->accionesBD($query);

        if (pg_num_rows($resp) > 0) {
            $row=pg_fetch_all($resp);
        } else {
            $row = [];
        }
        return $row;
    }
    /*onlyone conciliacion ***/

    public function cargarBancos(){   // lcdo Erick Brito

        $query= "SELECT * FROM bancos.v_maestrobanco";
        $resp =$this->accionesBD($query);

        if (pg_num_rows($resp) > 0) {
            $row=pg_fetch_all($resp);
        } else {
            $row = [];
        }
        return $row;
    }

    public function totalSaldoCuentas($usuario) {  // lcdo Jorge Niño
        $query = "SELECT SUM(saldo) as totalsc FROM bancos.cuentas";
        $query .= " WHERE usuario=" . $usuario;
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            $row=pg_fetch_all($res);
        } else {
            $row = -1;
        }
        return $row;
    }

        public function datosGraficos($id) {
            $xTipo=[]; $ingresos=[]; $egresos=[]; $saldos=[]; $egresosxCat=[]; $ingresosxCat=[]; $movsxCat=[];
            $saldosBancos=[];$activos=[];$pasivos=[];$porCobrar=[];$porPagar=[];$detalles=[];
            array_push($xTipo ,Array("IN"=>154236.39, "ND"=>927216.29, "NC"=>1874980.02));
            array_push($detalles, $this->reportes->DetallesPorCuenta($id));
            array_push($ingresos, $this->reportes->ingresosPorCuenta($id));
            array_push($egresos, $this->reportes->egresosPorCuenta($id));
            array_push($saldos, $this->reportes->saldoPorCuenta($id));
            array_push($egresosxCat, $this->reportes->egresosPorCategoria());
            array_push($ingresosxCat, $this->reportes->ingresosPorCategoria());
            array_push($movsxCat, $this->reportes->movimientosPorCategoriaxCuenta());
            array_push($saldosBancos, $this->reportes->saldoPorBanco());
            array_push($activos, $this->reportes->activosPorBanco());
            array_push($pasivos, $this->reportes->pasivosPorBanco());
            array_push($porCobrar, $this->reportes->activosPorBanco());
            array_push($porPagar, $this->reportes->pasivosPorBanco());
            $this->tiposLabels = array_keys($xTipo[0]);
            $this->movsxTipoValues = array_values($xTipo[0]);
            $this->cuentasLabels = array_keys($ingresos[0]);
            $this->ingresosValues=  array_values($ingresos[0]);
            $this->egresosValues = array_values($egresos[0]);
            $this->saldosValues = array_values($saldos[0]);
            $this->max1 = intval(max($ingresos[0]));
            $this->min1 = intval(min($ingresos[0]));
            $this->ingCatsLabels = array_keys($ingresosxCat[0]);
            $this->ingCatsValues = array_values($ingresosxCat[0]);
            $this->egrCatsLabels = array_keys($egresosxCat[0]);
            $this->egrCatsValues = array_values($egresosxCat[0]);
            $this->movsxCatsLabels = array_keys($movsxCat[0][0]);
            $this->movsCatsValues = array_values($movsxCat[0][0]);
            $this->movsCatsValues1 = array_values($movsxCat[0][1]);
            $this->movsCatsValues2 = array_values($movsxCat[0][2]);
            $this->movsCatsValues3 = array_values($movsxCat[0][3]);
            $this->movsCatsValues4 = array_values($movsxCat[0][4]);
            $this->bancosLabels = array_keys($saldosBancos[0]);
            $this->bancosValues = array_values($saldosBancos[0]);
            $this->activos = array_values($activos[0]);
            $this->pasivos = array_values($pasivos[0]);
            $this->porCobrar = array_values($porCobrar[0]);
            $this->porPagar = array_values($porPagar[0]);
            $this->planLabels = array_keys($this->reportes->plan);
            $this->planValues = array_values($this->reportes->plan);

            $datos = array(
                'tiposLabels' => array_keys($xTipo[0]),
                'cuentasLabels' => array_keys($detalles[0]),
                'movsxTipoValues' => array_values($xTipo[0]),
                'ingresosValues' => array_values($ingresos[0]),
                'egresosValues' => array_values($egresos[0]),
                'saldosValues' => array_values($saldos[0]),
                'max1' => intval(max($ingresos[0])),
                'min1' => intval(min($ingresos[0])),
                'ingCatsLabels' => array_keys($ingresosxCat[0]),
                'ingCatsValues' => array_values($ingresosxCat[0]),
                'egrCatsLabels' => array_keys($egresosxCat[0]),
                'egrCatsValues' => array_values($egresosxCat[0]),
                'movsxCatsLabels' => array_keys($movsxCat[0][0]),
                'movsCatsValues' => array_values($movsxCat[0][0]),
                'movsCatsValues1' => array_values($movsxCat[0][1]),
                'movsCatsValues2' => array_values($movsxCat[0][2]),
                'movsCatsValues3' => array_values($movsxCat[0][3]),
                'movsCatsValues4' => array_values($movsxCat[0][4]),
                'actxBanco' => array_values($activos[0]),
                'pasxBanco' => array_values($pasivos[0]),
                'porCobrar' => array_values($porCobrar[0]),
                'porPagar' => array_values($porPagar[0])
             );
            return json_encode($datos);
        }

    public function ingresosCSV() {
		$linea = 0;
        $archivo = fopen('csv/movimientos.csv', 'r');
        $array=[];
        while (!feof($archivo)) {
          $datos= fgets($archivo);
          $datos= utf8_decode($datos);
          $num=count(explode(';',$datos));
          $linea++;
          if($linea==1):
            $header=explode(';',$datos);
          else:
            $dato=explode(';',$datos);
            for ($columna = 0; $columna < $num; $columna++) {
                $arreglo[strtolower(trim($header[$columna]))] = strtolower(trim($dato[$columna]));
            }
            array_push($array,$arreglo);
          endif;
        }
        fclose($archivo);
        return json_encode($array);
    }


    public function egresosCSV() {
		$linea = 0;
        $archivo = fopen('csv/movimientos.csv', 'r');
        $array=[];
        while (!feof($archivo)) {
          $datos= fgets($archivo);
          $datos= utf8_decode($datos);
          $num=count(explode(';',$datos));
          $linea++;
          if($linea==1):
            $header=explode(';',$datos);
          else:
            $dato=explode(';',$datos);
            for ($columna = 0; $columna < $num; $columna++) {
                $arreglo[strtolower(trim($header[$columna]))] = strtolower(trim($dato[$columna]));
            }
            array_push($array,$arreglo);
          endif;

        }
        fclose($archivo);
        return json_encode($array);
    }

    public function buscarMovimientosCSV($banco, $tipo, $categoria, $subCategoria) {
        $archivo = fopen('csv/movimientos.csv', 'r');
        while (!feof($archivo)):
            $datos= fgets($archivo);
            $datos= utf8_decode($datos);
            $num=count(explode(';',$datos));
            $linea++;
            if($linea==1):
                $header=explode(';',$datos);
            else:
                $dato=explode(';',$datos);
                for ($columna = 0; $columna < $num; $columna++):
                    if($banco===strtolower(trim($dato[$columna])) and $tipo==='todo' and $categoria==='todo' and $subCategoria==='todo') {

                    }
                    $arreglo[strtolower(trim($header[$columna]))]= trim($dato[$columna]);
                endfor;
            endif;
        endwhile;
        fclose($archivo);
        return json_encode($dato);
    }

    public function cargarMovimientosCSV2($url) {
        error_reporting(0);
        $linea = 0;
        $archivo = fopen($url, 'r');
        $array=[];
        while (!feof($archivo)) {
         $datos= utf8_decode($datos);
          $datos= fgets($archivo);
          $num=count(explode(' ',$datos));
          $linea++;
          if($linea==1):
            $header=array("fecha","tipo",'c','descripcion',"referencia");
          else:
            $dato=preg_split("/[\t]/",$datos);
            //$dato=explode(' ',$datos);
            for ($columna = 0; $columna < $num; $columna++) {
                $arreglo[strtolower(trim($header[$columna]))]= strtolower(trim($dato[$columna]));
            }
            array_push($array,$arreglo);
          endif;
        }
        fclose($archivo);
        return json_encode($array);
    }

    public function cargarMovimientosCSVMercantil($url) {
        //error_reporting(0);
        $linea = 0;
        $archivo = fopen($url, 'r');
        $array=[];
        $monto = "";
        while (!feof($archivo)) {
          $datos= fgets($archivo);
          $datos= utf8_decode($datos);
          $dato=preg_split("/[\t]/",$datos);
          if (count($dato) > 1):
          $tmp = strtolower(trim($dato[1]));
          if (($tmp != 'saldo inicial') && ($tmp != 'saldo final')):
            $arreglo['fecha']=strtolower(trim($dato[0]));
            $desc = explode('-',$tmp);
            $arreglo['tipo']=strtolower(trim($desc[0]));
            $arreglo['descripcion']=strtolower(trim($desc[1]));
            $arreglo['referencia']=strtolower(trim($dato[2]));
            $arreglo['referencia_2']=strtolower(trim($dato[2]));
            if ($dato[3] != ""):
                $monto = trim($dato[3]);
            else:
                $monto = trim($dato[4]);
            endif;
            if(substr($monto, -3, 1)=='.'):
                $monto = str_replace(',' , '.' , $monto);
            else:
                $monto = str_replace('.' , '' , $monto);
                $monto = str_replace(',' , '.' , $monto);
            endif;
            $arreglo['monto'] = floatval($monto);
            array_push($array,$arreglo);
          endif;
        endif;
        }
        fclose($archivo);
        return json_encode($array);
    }
    public function cargarMovimientosCSVBanesco($url) {
        $campos = ['fecha'=>11, 'refrencia'=>12, 'descripcion'=>66, 'monto'=>27, 'saldo'=>30];
        $archivo = fopen($url, 'r');
        $array = [];
        //$header = [];
        if (!feof($archivo)):
            $datos = fgets($archivo);
            $datos= utf8_decode($datos);
            //$header=preg_split("/[\t]/",$datos);
            $tmp = preg_replace("/[\t]/", ";", $datos);
            if (count($tmp) > 1):
                $sep = 'tab';
            else:
                $tmp = explode(';',$datos);
                if (count($tmp) > 1):
                    $sep = ';';
                else:
                    $sep = 'fixed';
                endif;
            endif;
            $header = $this->getLineData($sep, $datos, $campos);
        endif;
        while (!feof($archivo)) {
            $dato = null;
            $datos = fgets($archivo);
            if ($datos != ""):
                $dato = $this->getLineData($sep, $datos, $campos);
                $arreglo['fecha']=strtolower(trim($dato[0]));
                $arreglo['referencia']=strtolower(trim($dato[1]));
                $arreglo['referencia_2']=strtolower(trim($dato[1]));
                $arreglo['descripcion']=strtolower(trim($dato[2]));
                $monto = trim($dato[3]);
                $monto = str_replace('.' , '' , $monto);
                $monto = str_replace(',' , '.' , $monto);
                $arreglo['monto'] = floatval($monto);
                //print_r($arreglo);echo("<br>");
                array_push($array,$arreglo);
            endif;
        }
        fclose($archivo);
        return json_encode($array);
    }

    public function cargarCSVBanesco($url) {
        $campos = ['fecha'=>11, 'refrencia'=>12, 'descripcion'=>66, 'monto'=>27, 'saldo'=>30];
        $archivo = fopen($url, 'r');
        $array = [];
        $i=1;
        while (!feof($archivo)) {
            $dato = null;
            $datos = fgets($archivo);
            $datos= utf8_decode($datos);
                if($i>2):
                    if ($datos != ""):
                        $dato = $this->getLineData(";", $datos, $campos);//preguntar a bernardo
                        $arreglo['fecha']=strtolower(trim($dato[0]));
                        $arreglo['referencia']=strtolower(trim($dato[1]));
                        $arreglo['descripcion']=strtolower(trim($dato[2]));
                        $arreglo['referencia_2']=strtolower(trim($dato[1]));
                        $monto = trim($dato[3]);
                        $monto = str_replace('.' , '' , $monto);
                        $monto = str_replace(',' , '.' , $monto);
                        $arreglo['monto'] = floatval($monto);
                        array_push($array,$arreglo);
                    endif;
                endif;
                $i++;
        }
        fclose($archivo);
        return json_encode($array);
    }
    public function cargarCSVBNC($url) {
        $campos = ['fecha'=>11, 'refrencia'=>12, 'descripcion'=>66, 'monto'=>27, 'saldo'=>30];
        $archivo = fopen($url, 'r');
        $array = [];
        $i=1;
        while (!feof($archivo)) {
            $dato = null;
            $datos = fgets($archivo);
	        $datos= utf8_decode($datos);
                if($i>3):
                    if ($datos != ""):
                            $dato = $this->getLineData("tab", $datos, $campos);//preguntar a bernardo
                            $dato =explode(";",$dato); 
                            if(strtolower(trim($dato[5]))!='saldo inicial'):
                            $arreglo['fecha']=strtolower(trim($dato[0]));
                            $arreglo['referencia']=strtolower(trim($dato[2]));
                            $arreglo['referencia_2']=strtolower(trim($dato[10]));
                            $arreglo['descripcion']=strtolower(trim($dato[5]));
                            if($dato[7]==0):
                                $monto = trim($dato[8]);
                            else:
                                $monto = trim($dato[7]);
                            endif;
                            $monto = str_replace('.' , '' , $monto);
                            $monto = str_replace(',' , '.' , $monto);
                            $arreglo['monto'] = floatval($monto);
                            array_push($array,$arreglo);
                        endif;
                    endif;
                endif;
                $i++;
        }
        fclose($archivo);
        return json_encode($array);
    }
    public function cargarCSVBOD($url) {
        $campos = ['fecha'=>14, 'tipo'=>13,'refrencia'=>14, 'descripcion'=>34, 'monto'=>13, 'saldo'=>0];
        $archivo = fopen($url, 'r');
        $array = [];
        $i=1;
        while (!feof($archivo)) {
            $dato = null;
            $datos = fgets($archivo);
            $datos= utf8_decode($datos);
                if($i>8):
                    if ($datos != ""):
                        $dato = $this->getLineData("fixed2", $datos, $campos);//preguntar a bernardo
                        $arreglo['fecha']=strtolower(trim($dato[0]));
                        $arreglo['referencia']=strtolower(trim($dato[2]));
                        $arreglo['referencia_2']=strtolower(trim($dato[2]));
                        $arreglo['descripcion']=strtolower(trim($dato[3]));
                        $monto = trim($dato[4]);
                        $arreglo['monto'] = floatval($monto);
                        array_push($array,$arreglo);
                    endif;
                endif;
                $i++;
        }
        fclose($archivo);
        return json_encode($array);
    }
    public function cargarCSVMER($url) {
        $datos=null;
        $archivo = fopen($url, 'r');
        $array = [];
        $tra=false;
        while (!feof($archivo)) {
            $datos = fgets($archivo);
            $datos= utf8_decode($datos);
            if(trim($datos)==="<STMTTRN>"):
                $tra=true;
            elseif(trim($datos)==="</STMTTRN>"):
                $tra=false;
                array_push($array,$this->array);
            endif;

            if($tra==true):
                $datos=explode(">",$datos);
                if($datos!=="<STMTTRN"):
                    $this->ordenarMerc($datos);
                endif;
            endif;
        }
        fclose($archivo);
        return json_encode($array);
    }
    private function ordenarMerc($d=[]){
        switch (trim($d[0])) {
                case '<TRNTYPE':
                $this->array['tipo']=trim($d[1]);
                break;
                case '<DTPOSTED':
                $this->array['fecha']=trim($d[1]);
                break;
                case '<TRNAMT':
                $this->array['monto']=trim($d[1]);
                break;
                case '<FITID':
                $this->array['desc']=trim($d[1]);
                break;
                case '<REFNUM':
                $this->array['referencia']=trim($d[1]);
                break;
                case '<MEMO':
                $this->array['descripcion']=trim($d[1]);
                break;
        }
    }
    public function CargarCSV($url) {
        $datos=null;
        $archivo = fopen($url, 'r');
        $cabecera="";
        if (!feof($archivo)):
            $datos = fgets($archivo);
            //$datos= utf8_decode($datos);
            $cabecera =$datos;

        endif;
        fclose($archivo);
        return json_encode($cabecera);
    }
    public function CargarCSV2($url) {
        $datos=null;
        $archivo = fopen($url, 'r');
        $cabecera = [];
        $con=1;
        while (!feof($archivo)) {
            $datos = fgets($archivo);
            //$datos= utf8_decode($datos);
            if($con==4):
            array_push($cabecera,$datos);
            break;
            endif;
            $con++;
        }
        fclose($archivo);
        return json_encode($cabecera);
    }
    public function CargarCSV3($url) {
        $datos=null;
        $archivo = fopen($url, 'r');
        $cabecera = [];
        $con=1;
        while (!feof($archivo)) {
            $datos = fgets($archivo);
            //$datos= utf8_decode($datos);
            if($con==32):
            array_push($cabecera,$datos);
            break;
            endif;
            $con++;
        }
        fclose($archivo);
        return json_encode($cabecera);
    }

    private function getLineData($sep, $datos, $campos) {
        switch ($sep):
            case 'tab':
                $dato = preg_replace("/[\t]/", ";", $datos);
                break;
            case ';':
                $dato = explode(';',$datos);
                break;
            case 'fixed':
                $start = 0;
                foreach ($campos as $key=>$val):
                    $dato[] = str_replace('ó','o',trim(substr($datos, $start, $val)));
                    $start+=$val;
                endforeach;
                break;
            case 'fixed2':
                $start = 0;
                foreach ($campos as $key=>$val):

                    $dato[] = trim(substr($datos, $start, $val));
                    $start+=$val;
                endforeach;
                break;
        endswitch;
        return $dato;
    }


}

class Bancos {
    protected $bd;
    protected $coleccion;

    public function __construct() {
        //print "Constructing " . __CLASS__ . "\n";.
        $this->bd = new Data();
        $this->coleccion = "bancos.bancos";
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
    }

    public function listaBancos() {
        $this->bd->startConn();
        $res = $this->bd->coleccion($this->coleccion);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function listaBancosUsuario($key) {
        /*$query = "SELECT  bancos.cuentas.id, substring(bancos.cuentas.numero from 16 for 4) as cuenta, bancos.bancos.razon_comercial,bancos.bancos.id as idB  FROM " . $this->coleccion;
        $query .= " INNER JOIN bancos.cuentas";
        $query .= " ON " . $this->coleccion . ".id=cuentas.banco";
        $query .= " WHERE cuentas.usuario=$key";*/
        $query="select * from bancos.v_cuenta_descripcion as b
        WHERE usuario=$key and tipo=1 and (select count(*) from maestros.identificar_banco where id_banco=b.idb) >0 ";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }


    public function contarCuentas($key = null) {
        //$query = "SELECT banco,COUNT(banco) as num_cuentas FROM cuentas GROUP BY banco";
        $query = "SELECT id FROM cuentas";
        if ($key != null) {
            $query .= " WHERE banco=$key";
        }
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        /*
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret = $row['num_cuentas'];
            }
        } else {
            $ret = 0;
        }
        */
        $ret = pg_num_rows($res);
        return $ret;
    }


    public function contarCuentasUsuario($usuario,$key = null) {
        $query = "SELECT id FROM cuentas WHERE usuario=$usuario";
        if ($key != null) {
            $query .= "AND bancos=$key";
        }
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        /*
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret = $row['num_cuentas'];
            }
        } else {
            $ret = 0;
        }
        */
        $ret = pg_num_rows($res);
        return $ret;
    }
}

class Cuentas {
    protected $bd;
    protected $coleccion;

    public function __construct() {
        //print "Constructing " . __CLASS__ . "\n";.
        $this->bd = new Data();
        $this->coleccion = "cuentas";
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
    }

    public function listaCuentas() {
        $this->bd->startConn();
        $res = $this->bd->coleccion($this->coleccion);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }
}

class Movimientos {
    protected $bd;
    protected $coleccion;
    protected $coleccion_info;

    public function __construct() {
        //print "Constructing " . __CLASS__ . "\n";.
        $this->bd = new Data();
        $this->coleccion = "movimientos";
        $this->coleccion_info = "movimientos_info";
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
    }


    public function listaMovimientos($keys = null) {
        $query = "SELECT " . $this->coleccion . ".*, " . $this->coleccion_info . ".* FROM " . $this->coleccion;
        //$query .= " LEFT JOIN " . $this->coleccion_info;
        //$query .= " ON " . $this->coleccion . ".id=" . $this->coleccion_info . ".id";
        if ($keys != null) {
            $query .= "WHERE";
            foreach ($keys as $key => $val) {
                $query .= "$key=$val,";
            }
        }
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function insertarMovimiento($query) {
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        return $res;
    }
}

class Reportes {
    private $db;
    private $usuario;
    public $totalPorTipo;
    public $ingresosPorCuenta;
    public $egresosPorCuenta;

    /*
    public function __construct() {
        //print "Constructing " . __CLASS__ . "\n";.
        $this->bd = new Data();
    }
    */
    public function __construct($userId = null) {
        //print "Constructing " . __CLASS__ . "\n";.
        $this->bd = new Data();
        if ($userId != null) {
            $this->usuario = $userId;
            $this->totalPorTipo = $this->totalPorTipo();
            $this->ingresosPorCuenta = $this->ingresosPorCuenta();
            $this->egresosPorCuenta = $this->egresosPorCuenta();
        }
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
    }

    public function totalPorTipo() {
        $query = "SELECT tipo,SUM(monto) as total FROM movimientos";
        $query .= " WHERE usuario=" . $this->usuario;
        $query .= " GROUP BY tipo";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function ingresosPorCuenta() {
        $query = "SELECT cuenta,SUM(monto) as total FROM movimientos";
        $query .= " WHERE monto>0 AND usuario=" . $this->usuario;
        $query .= " GROUP BY cuenta";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function egresosPorCuenta() {
        $query = "SELECT cuenta,SUM(monto) as total FROM movimientos";
        $query .= " WHERE monto<0 AND usuario=" . $this->usuario;
        $query .= " GROUP BY cuenta";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function saldoPorBanco() {
        $query = "SELECT cuenta,SUM(monto) as total FROM movimientos";
        $query .= " WHERE monto<0 AND usuario=" . $this->usuario;
        $query .= " GROUP BY banco";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function saldoPorCuenta() {
        $query = "SELECT cuenta,SUM(monto) as total FROM movimientos";
        $query .= " WHERE monto<0 AND usuario=" . $this->usuario;
        $query .= " GROUP BY cuenta";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }
}

class Reportes_Test {
    public $totalPorTipo;
    public $ingresosPorCuenta;
    public $egresosPorCuenta;
    public $bancos;
    public $cuentas;
    public $catIngresos;
    public $catEgresos;
    public $categorias;
    public $saldos;
    public $catInv;
    public $inversiones;
    public $plan;

    public function __construct() {
        $this->bd = new Data();
        $this->bancos = Array('Mercantil banco','Banesco','Banco Provincial','Banco Venezuela','Banco Exterior');
        $this->cuentas = Array('Cte. Mercantil','Cte. Banesco','Cte. Provincial','Fid. Venezuela','Inv. Exterior');
        $this->catIngresos = Array('Desarrollo','Consultoria','Servicios','Otros','Intereses');
        $this->catEgresos = Array('Nomina','Proveedores','Servicios','Financiamiento','Desarrollo','Com. ventas','Com. bancos','Otros');
        $this->categorias = [];
        array_push($this->categorias, $this->catIngresos);
        array_push($this->categorias, $this->catEgresos);
        $this->catInv = Array('acciones','bonos','cryptoactivos');
        $this->plan = Array('Desarrollo'=>1348376.00, 'Servicios'=>2584785.00, 'Nomina'=>-2548000.00, 'Intereses'=>254874.00, 'Creditos'=>-6854785.00);
        $this->saldos=Array("Mercantil"=>1258541.15, "Banesco"=>3005802.32, "Venezuela"=>128987.79);
    }

    public function __destruct() {
    }

    public function listaBancos($usuario) {
        $query = "Select (select razon_social from bancos.bancos where bancos.bancos.id=bancos.cuentas.banco) as nombre, SUM(saldo) as total FROM bancos.cuentas";
        $query .= " WHERE bancos.cuentas.usuario=" . $usuario;
        $query .= " GROUP BY banco";
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function listacuenta($usuario) {
        $query = "Select bancos.bancos.razon_social as nombre,  substring(bancos.cuentas.numero from 16 for 4) as cuenta, saldo as total FROM bancos.cuentas inner join bancos.bancos on bancos.cuentas.banco=bancos.bancos.id ";
        $query .= " WHERE bancos.cuentas.usuario=" . $usuario;
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }
    public function listacuentaEI($usuario) {
        $query = "Select bancos.bancos.razon_social as nombre,  substring(bancos.cuentas.numero from 16 for 4) as cuenta,
        (select sum(bm.monto) from bancos.movimientos AS bm where bm.monto>0 and bm.usuario=bancos.cuentas.usuario  and bm.cuenta=bancos.cuentas.id) as ingreso,
        (select sum(bm.monto) from bancos.movimientos AS bm where bm.monto<0 and bm.usuario=bancos.cuentas.usuario  and bm.cuenta=bancos.cuentas.id) as egreso
        FROM bancos.cuentas inner join bancos.bancos on bancos.cuentas.banco=bancos.bancos.id ";
        $query .= " WHERE bancos.cuentas.usuario=" . $usuario;
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function totIngresosEgresos() {
        $ret['ingresos'] = rand(5000000,50000000);
        $ret['egresos'] = rand(500000,20000000);
        return $ret;
    }

    public function porCobrarPagar() {
        $ret['cobrar'] = rand(5000000,50000000);
        $ret['pagar'] = rand(1000000,35000000);
        return $ret;
    }

    public function DetallesPorCuenta($id) {
        $res=$this->listacuenta($id);
        foreach($res as $key => $value){
            $ret[$value['nombre'].' '.$value['cuenta']]=$value['total'];
        }
       return $ret;
    }
    public function ingresosPorCuenta($id) {
        $res=$this->listacuentaEI($id);
        foreach($res as $key => $value){
            $ret[$value['nombre'].' '.$value['cuenta']]=$value['ingreso'];
        }
       return $ret;
    }

    public function egresosPorCuenta($id) {
        $res=$this->listacuentaEI($id);
        foreach($res as $key => $value){
            $ret[$value['nombre'].' '.$value['cuenta']]=$value['egreso'];
        }
       return $ret;
    }

    public function saldoPorBanco() {
        foreach ($this->bancos as $value) {
            $ret[$value] = rand(3000000,50000000);
        }
        return $ret;
    }

    public function saldoPorCuenta($id) {
        $res=$this->listacuenta($id);
        foreach($res as $key => $value){
            $ret[$value['nombre'].' '.$value['cuenta']]=$value['total'];
        }
       return $ret;
    }

    public function saldosxCuenta() {
        foreach ($this->cuentas as $value) {
            $ret[$value]['saldo_diferido'] = rand(10000,500000);
            $ret[$value]['saldo_bloqueado'] = rand(10000,500000);
            $ret[$value]['saldo_disponible'] = rand(300000,5000000);
        }
        return $ret;
    }

    public function ingresosPorCategoria2($usuario) {
        $query = "SELECT movimientos_info.subcategoria,subcategorias.titulo,SUM(movimientos.monto) as total FROM bancos.movimientos_info";
        $query .= " INNER JOIN bancos.movimientos ON bancos.movimientos.id = bancos.movimientos_info.id";
        $query .= " INNER JOIN bancos.subcategorias ON bancos.subcategorias.id = bancos.movimientos_info.subcategoria";
        $query .= " WHERE movimientos.monto>0 AND movimientos.usuario=" . $usuario;
        $query .= " GROUP BY movimientos_info.subcategoria,subcategorias.titulo";
        /*
        $query = "SELECT movimientos.cuenta,movimientos_info.subcategoria,subcategorias.titulo,SUM(movimientos.monto) as total FROM bancos.movimientos";
        $query .= " INNER JOIN bancos.movimientos_info ON bancos.movimientos.id = bancos.movimientos_info.id";
        $query .= " INNER JOIN bancos.subcategorias ON bancos.movimientos_info.id = bancos.subcategorias.id";
        $query .= " WHERE monto<0 AND usuario=" . $this->usuario;
        $query .= " GROUP BY movimientos_info.subcategoria";*/
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function egresosPorCategoria2($usuario) {
        $query = "SELECT movimientos_info.subcategoria,subcategorias.titulo,SUM(movimientos.monto) as total FROM bancos.movimientos_info";
        $query .= " INNER JOIN bancos.movimientos ON bancos.movimientos.id = bancos.movimientos_info.id";
        $query .= " INNER JOIN bancos.subcategorias ON bancos.subcategorias.id = bancos.movimientos_info.subcategoria";
        $query .= " WHERE movimientos.monto<0 AND movimientos.usuario=" . $usuario;
        $query .= " GROUP BY movimientos_info.subcategoria,subcategorias.titulo";
        /*
        $query = "SELECT movimientos.cuenta,movimientos_info.subcategoria,subcategorias.titulo,SUM(movimientos.monto) as total FROM bancos.movimientos";
        $query .= " INNER JOIN bancos.movimientos_info ON bancos.movimientos.id = bancos.movimientos_info.id";
        $query .= " INNER JOIN bancos.subcategorias ON bancos.movimientos_info.id = bancos.subcategorias.id";
        $query .= " WHERE monto<0 AND usuario=" . $this->usuario;
        $query .= " GROUP BY movimientos_info.subcategoria";*/
        $this->bd->startConn();
        $res = $this->bd->query($query);
        $this->bd->stopConn();
        if (pg_num_rows($res) > 0) {
            while ($row=pg_fetch_assoc($res)) {
                $ret[] = $row;
            }
        } else {
            $ret = -1;
        }
        return $ret;
    }

    public function ingresosPorCategoria() {
        $min = 100000;
        $max = 1000000;
        foreach ($this->catIngresos as $value) {
            $ret[$value] = rand($min,$max);
        }
        return $ret;
    }

    public function egresosPorCategoria() {
        $min = -500000;
        $max = -50000;
        foreach ($this->catEgresos as $value) {
            $ret[$value] = rand($min,$max);
        }
        return $ret;
    }

    public function movimientosPorCategoria() {
        $min = 100000;
        $max = 1000000;
        foreach ($this->catIngresos as $value) {
            $ret[$value] = rand($min,$max);
        }
        $min = -500000;
        $max = -50000;
        foreach ($this->catEgresos as $value) {
            $ret[$value] = rand($min,$max);
        }
        return $ret;
    }

    public function movimientosPorCategoriaxCuenta() {
        for ($i = 0; $i < count($this->cuentas); $i++) {
            $min = 100000;
            $max = 1000000;
            foreach ($this->catIngresos as $value) {
                $ret[$i][$value] = rand($min,$max);
            }
            $min = -500000;
            $max = -50000;
            foreach ($this->catEgresos as $value) {
                $ret[$i][$value] = rand($min,$max);
            }
        }
        return $ret;
    }

    public function activosPorBanco() {
        foreach ($this->bancos as $value) {
            $ret[$value] = rand(3000000,50000000);
        }
        return $ret;
    }

    public function pasivosPorBanco() {
        foreach ($this->bancos as $value) {
            $ret[$value] = rand(100000,30000000);
        }
        return $ret;
    }

    public function porCobrar() {
        foreach ($this->bancos as $value) {
            $ret[$value] = rand(3000000,50000000);
        }
        return $ret;
    }

    public function porPagar() {
        foreach ($this->bancos as $value) {
            $ret[$value] = rand(1000000,30000000);
        }
        return $ret;
    }

    public function inversiones() {
        foreach ($this->catInv as $value) {
            $ret[$value] = rand(1000000,5000000);
        }
        return $ret;
    }
}


?>
