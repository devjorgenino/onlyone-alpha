<?php
require_once("classes/classes.data.php");
class Home_Model {
    public $bd;
    public $referencia;
    public $passwd;
    public $activo=true;
    public function __construct() {
        $this->bd = new Data();
    }
    public function login() {
        $query="select * from seguridad.usuarios where referencia='".$this->referencia."' and passwd='".$this->passwd."' and activo='".$this->activo."' ";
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
}
?>
