<?php

class Data {
    protected $dbName;
    public $dbServer;

    /*public function __construct() {
        //print "Constructing " . __CLASS__ . "\n";.
        $this->dbServer = new myPostgreDB();
        //$this->dbServer->connect();
    }*/

    public function __construct($db = null) {
        //print "Constructing " . __CLASS__ . "\n";
        $this->dbServer = new myPostgreDB();
        if ($db != null) {
            $this->dbName = $db;
            $this->dbServer->setDB($this->dbName);
        }
        //$this->dbServer->connect();
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
        //$this->dbServer->disconnect();
    }

    public function startConn() {
        $this->dbServer->connect();
    }

    public function stopConn() {
        $this->dbServer->disconnect();
    }

    public function buscarPorId($collection, $key) {
        $query = "SELECT * FROM $collection WHERE id=$key";
        $ret = $this->dbServer->getQuery($query);
        return $ret;
    }

    public function buscarPorRef($collection, $key) {
        $query = "SELECT * FROM $collection WHERE referencia=$key";
        $ret = $this->dbServer->getQuery($query);
        return $ret;
    }

    public function buscarUsuarioId($id) {
        $res = $this->findById("usuarios", $id);
        $ret = pg_fetch_object($res, 0, "Usuario");
        return $ret;
    }

    public function coleccion($key) {
        $query = "SELECT * FROM $key";
        $ret = $this->dbServer->getQuery($query);
        return $ret;
    }

    public function query($query) {
        $ret = $this->dbServer->getQuery($query);
        return $ret;
    }

}

class myPostgreDB {
    protected $conn;
    private $host = "localhost";
    //private $host = "vps1.geekhack.net.ve";
    private $port = "5432";
    private $user = "geekhack";
    private $pass = "geekHACK-12345+";
    private $dbName = "onlyone";

    /*private $host = "localhost";
    private $port = "5432";
    private $user = "postgres";
    private $pass = "dev123";
    private $dbName = "onlyone";*/

    private $db;
    private $strConn = "";

    public function __construct() {
        //print "Constructing " . __CLASS__ . "\n";
        $this->setStringConnection();
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
       // $this->disconnect();
    }

    public function host() {
        return $this->host;
    }

    public function dbName() {
        return $this->dbName;
    }

    public function connect() {
        $this->conn = pg_connect($this->strConn);
    }

    public function disconnect() {
        $close = false;
        if ($this->conn != null) {
            $close = pg_close($this->conn);
        }
        if ($close) {
            //echo 'La desconexion de la base de datos se ha hecho satisfactoriamente';
        } else {
            //echo 'Ha sucedido un error inexperado en la desconexion de la base de datos';
        }
        return $close;
    }

    private function setStringConnection() {
        $this->strConn = "host='".$this->host . "'port='" . $this->port . "'dbname='" .  $this->dbName . "'user='" . $this->user . "'password='" . $this->pass . "'";
    }

    public function setDB($db) {
        $this->dbName = $db;
        $this->setStringConnection();
    }

    public function getQuery($sql) {
        $result = pg_query($this->conn, $sql);
        return $result;
    }

}

class myMongoDB {
    protected $conn;
    private $host="localhost";
    private $port="27017";
    private $user="inventoryHACK";
    private $passwd="inventoryHACK-geekhack";
    private $db;
    private $strConn="";
    public $bulk;

    /*public function __construct() {
        //print "Constructing " . __CLASS__ . "\n";
        $this->strConn="mongodb://" . $this->user . ":" . $this->passwd . "@" . $this->host . ":" . $this->port;
        $this->bulk = new MongoDB\Driver\BulkWrite;
        $this->connect();
    }*/

    public function __construct($data = null) {
        //print "Constructing " . __CLASS__ . "\n";
        if ($data != null) {
            $this->host=$data["host"];
            $this->port=$data["port"];
            $this->user=$data["user"];
            $this->passwd=$data["passwd"];
            if (is_set($data["db"])) {
                $this->db=$data["db"];
            }
        }
        $this->strConn="mongodb://" . $this->user . ":" . $this->pass . "@" . $this->host . ":" . $this->port;
        $this->bulk = new MongoDB\Driver\BulkWrite;
        $this->connect();
    }

    public function __destruct() {
        //print "Destroying " . __CLASS__ . "\n";
        $this->disconnect();
    }

    public function connect() {
        $this->conn = new MongoDB\Driver\Manager($this->strConn);
    }

    public function disconnect() {

    }

    function getQuery($collection,$sql) {
        $curson =null;
        $options = [];
	    $query = new MongoDB\Driver\Query($sql, $options);
        $res = $this->conn->executeQuery($collection, $query)->toArray();
        //$res='{ "record":'.json_encode($res).'}'
	    return $res;
    }
    /*
    function getQuery($collection,$sql,$field = null) {
        $field!=null ? $options = array($field => 1) : $options = [];
	    $query = new MongoDB\Driver\Query($sql, $options);
  	    $res = $this->conn->executeQuery($collection, $query)->toArray();
	    return $res;
    }
    */
    function getQuerySorted($collection, $sql, $field) {
        $options = array($field => 1);
	    $query = new MongoDB\Driver\Query($sql, $options);
  	    $res = $this->conn->executeQuery($collection, $query)->toArray();
	    return $res;
    }

    public function bulkWrite($collection, $bulk) {
        $res = $this->conn->executeBulkWrite($collection, $bulk);
        return $res;
    }

    public function bulkUpdate($collection, $set, $id) {
        $bulk->update(
	        ['_id' => intval($id)],
	        ['$set' => $set],
	        ['multi' => false]
        );
        $res= $conn->executeBulkWrite($collection, $bulk);
        return $res;
    }

    public function bulkInsert($collection, $set) {
        $bulk->insert($set);
        $res= $conn->executeBulkWrite($collection, $bulk);
        return $res;
    }

}

?>