<?php
  session_name("onlyone");
  session_start();
  require_once 'model/model.app.php';
  $app = new myApp();
  $model = new App_Model($_SESSION['usuario']);
  //echo $_SESSION['usuario'];die();

?>

<!DOCTYPE html>
<html lang="es">
<head>

  <meta charset="utf-8">
  <meta http-equiv="X-UA-Compatible" content="IE=edge">
  <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
  <meta name="description" content="">
  <meta name="author" content="">

  <title><?php echo($app->title()); ?></title>
  <link rel="stylesheet" href="assets/css/fontawesome-all.min.css">

  <!--NUEVOS-->
  <!-- Custom fonts for this template-->
  <link href="assets/vendor/fontawesome-free/css/all.min.css" rel="stylesheet" type="text/css">

  <!-- Page level plugin CSS-->
  <link href="assets/vendor/datatables/dataTables.bootstrap4.css" rel="stylesheet">
  <link rel="stylesheet" href="assets/vendor/datatables/responsive.bootstrap4.min.css">

  <!-- Custom styles for this template-->
  <link href="assets/css/sb-admin.css" rel="stylesheet">

  <link rel="stylesheet" href="assets/css/style.css">
  <link rel="stylesheet" href="assets/css/apppagos.css">
  
  <!--link rel="stylesheet" href="assets/css/calendario.css"-->

</head>

<!--script src="assets/js/jquery.min.js"></script>
<script src="assets/vendor/chart.js/Chart.min.js"></script>
<script src="assets/vendor/chart.js/Chart.bundle.min.js"></script>
<script src="assets/js/utils.js"></script-->

<body id="page-top" style="">

  <div id="wrapper" style="overflow-x: hidden;">
    <?php require_once 'menu.top.php'; ?>