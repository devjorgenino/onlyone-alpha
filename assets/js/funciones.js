$(function() {
	$("#tablaSaldo").DataTable();
	$(document).on("change", "#bancoo", function(event) {

		var codigo =$("#bancoo option:selected").data('cod');
		switch ($("#tipoCuenta").val()) {
			case "1": {
				if(codigo==undefined){
					$("#cambioNumBancoo").html('<span class="input-group-text" id="basic-addon1">---</span>');
				}
				else
				{
					$("#cambioNumBancoo").html('<span class="input-group-text" id="basic-addon1">'+codigo+'</span>');
					$("#codBancoo").val(codigo);
				}
				break;
			}
			case "0": {
				$("#cambioNumBancoo").html(
					'<span class="input-group-text" id="basic-addon1">---</span>'
				);
			}
		}
	});

	/* ---------------------------------------------------------------------------------------------------------------------------- */

	$(document).on("keyup", "#montoCuenta", function() {
		if ($("#montoCuenta").val() != "") {
			$("#enviarFormulario").removeAttr("disabled");
		} else {
			$("#enviarFormulario").prop("disabled", true);
		}
	});
	$(document).on("keyup", "#montoCuentae", function() {
		if ($("#montoCuentae").val() != "") {
			$("#formularioe").removeAttr("disabled");
		}
	});
	$(document).on("keyup", "#numCuentae", function() {
		if ($("#numCuentae").val() != "") {
			$("#formularioe").removeAttr("disabled");
		}
		
	});

	/* -----------------------------------------------------------------------------------------------------------------------------  */

	$("#formulario").submit(function(e) {
		e.preventDefault();
		var datos = $("#formulario").serialize();
		//console.log(datos);
		$.ajax({
			type: "POST",
			url: "?c=app&a=datosCuenta",
			data: datos,
			beforeSend: function() {
				$("#cn").html(
					'<div class="alert alert-info text-center msj_margen" >Guardando Cuentas</div>'
				);
			},
			error: function() {
				$("#cn").html(
					'<div class="alert alert-danger">Oops, Estimado Usuario Ha Ocurrido Un Error<br>Intente Nuevamente </div>'
				);
			},
			success: function(data) {
				$("#cn").html(data);
			}
		});
		return false;
	});
	//***********************************************************************************************************************************************

	$("#formularioee").submit(function(e) {
		e.preventDefault();
		var datos = $("#formularioee").serialize();
		$.ajax({
			type: "POST",
			url: "?c=app&a=ModificarCuenta",
			data: datos,
			beforeSend: function() {
				$("#ce").html(
					'<div class="alert alert-info text-center msj_margen" >Guardando Cuentas</div>'
				);
			},
			error: function() {
				$("#ce").html(
					'<div class="alert alert-danger">Oops, Estimado Usuario Ha Ocurrido Un Error<br>Intente Nuevamente </div>'
				);
			},
			success: function(data) {
				$("#ce").html(data);
			}
		});
		return false;
	});
	//********************************************************************************************************************************************
	$("#formularioMovimiento").submit(function(e) {
		e.preventDefault();
		var datos = $("#formularioMovimiento").serialize();
		console.log(datos);
		$.ajax({
			type: "POST",
			url: "?c=app&a=editarMovimiento",
			data: datos,
			beforeSend: function() {
				$("#msjModalMovimiento").html(
					'Verificando en base de dato  <br> <img src="assets/img/iconoCargando.gif" class="img-fluid float-sm-righ" style="width: 130px; height: 100px;" >'
				);
				$("#msjModalMovimiento").removeClass("alert-danger");
				$("#msjModalMovimiento").css("display", "block");
			},
			success: function(data) {
				$("#detalleMovimiento").css("display", "block");

				$("#msjModalMovimiento").html(data);
				$("#msjModalMovimiento").fadeIn();
				setTimeout(function() {
					$("#msjModalMovimiento").hide("slow");
					$(".movimiento").modal("hide");
				}, 3000);

				tablaMovimiento();
			},
			error: function() {
				console.log("error");
			}
		});
		return false;
	});
	// ***************************************************************************************************************************
	$(".movimiento").on("show.bs.modal", function(event) {
		var idMovimiento = $(event.relatedTarget).data("idmovi");
		$("#detalleMovimiento").html("");
		$.ajax({
			type: "POST",
			url: "index.php?c=app&a=detalleMovimiento",
			data: { idMovimiento: idMovimiento },
			beforeSend: function() {
				$("#msjModalMovimiento").html(
					'Un Momento, Consultando en Base de Datos  <br> <img src="assets/img/iconoCargando.gif" class="img-fluid float-sm-righ" style="width: 130px; height: 100px;" >'
				);
				$("#msjModalMovimiento").removeClass("alert-danger");
				$("#msjModalMovimiento").css("display", "block");
				$("#msjModalMovimiento").fadeIn();
				setTimeout(function() {
					$("#msjModalMovimiento").hide("slow");
				}, 3000);
			},
			success: function(data) {
				$("#detalleMovimiento").css("display", "block");

				$("#detalleMovimiento").html(data);
			},
			error: function() {
				console.log("error");
			}
		});
	});

	$('#pagesDropdown').on('click',function(){
		$('.pagesDropdown').toggle();
		$('.pagesDropdown1').hide();
		$('.pagesDropdown2').hide();
		$('.pagesDropdown3').hide();
		$('.userDropdown').hide();
	});

	$('#pagesDropdown1').on('click',function(){
		$('.pagesDropdown1').toggle();
		$('.pagesDropdown').hide();
		$('.pagesDropdown2').hide();
		$('.pagesDropdown3').hide();
		$('.userDropdown').hide();
	});

	$('#pagesDropdown2').on('click',function(){
		$('.pagesDropdown2').toggle();
		$('.pagesDropdown').hide();
		$('.pagesDropdown1').hide();
		$('.pagesDropdown3').hide();
		$('.userDropdown').hide();
	});

	$('#pagesDropdown3').on('click',function(){
		$('.pagesDropdown3').toggle();
		$('.pagesDropdown').hide();
		$('.pagesDropdown1').hide();
		$('.pagesDropdown2').hide();
		$('.userDropdown').hide();
	});

	$('#userDropdown').on('click',function(){
		$('.userDropdown').toggle();
		$('.pagesDropdown').hide();
		$('.pagesDropdown1').hide();
		$('.pagesDropdown2').hide();
		$('.pagesDropdown3').hide();
	});



}); /// Fin ready document
/** Modal crear productos */
function productosSelect(id){
	var data;
	var div="#cn";
	var url="index.php?c=app&a=consultarMaestros";
	var msj="Consultando Bancos...";
			switch (id.value) {
				case "1":
					data=1;
					peticionAjax(url,data,msj,div,"#banco"); 
					desabitarBotonesCuenta(1);
					maskSelector2("1");
				break;
				case "2":
					data=1;
					desabitarBotonesCuenta(1);
					peticionAjax(url,data,msj,div,"#banco"); 
					maskSelector2("2");
				break;
				case "3":
					data=2;
					desabitarBotonesCuenta(1);
					peticionAjax(url,data,msj,div,"#banco"); 
					maskSelector2("3");
				break;
				case "4":
					data=1;
					desabitarBotonesCuenta(1);
					peticionAjax(url,data,msj,div,"#banco"); 
					maskSelector2("4");
				break;				
				default:
					desabitarBotonesCuenta(1);
					break;
			}
}
function desabitarBotonesCuenta(nivel){
	if(nivel===1){
		$("#banco").attr('disabled','disabled');
		$("#divisa").attr('disabled','disabled');
		$("#numCuenta").attr('disabled','disabled');
		$("#numCuenta").val('');
		$("#montoCuenta").attr('disabled','disabled');
		$("#montoCuenta").val('');
		$("#tc").html("");
		$("#ts").html("");
	}else{
		$("#divisa").attr('disabled','disabled');
		$("#numCuenta").attr('disabled','disabled');
		$("#montoCuenta").attr('disabled','disabled');
		$("#numCuenta").val('');
		$("#montoCuenta").val('');
		$("#tc").html("");
		$("#ts").html("");
	}
}
function divisaSelect(){
	var codigo =$("#banco option:selected").data('cod');
	var codigo2 =$("#divisa option:selected").data('cod');
	$("#numCuenta").removeAttr("disabled");
	$("#montoCuenta").removeAttr("disabled");
	$("#codigoB").val(codigo);
	$("#tc").html(codigo);
	$("#ts").html(codigo2);
	var c =$("#tipoCuenta option:selected").val();
	console.log("estoyn mostrando c"+c);
	if(c==="1"){
		$("#tc").css("display", "block");
	}else{
		$("#tc").css("display", "none");
	}
}
function bancosSelect(id){
	var data;
	var div="#cn";
	var url="index.php?c=app&a=consultarMaestrosD";
	var msj="Consultando Divisa...";
	var codigo =$("#banco option:selected").data('cod');
			switch (id.value) {
				case "1":
					desabitarBotonesCuenta(2);
					data="fisica";
					peticionAjax(url,data,msj,div,"#divisa"); 
				break;	
				case "2":
					desabitarBotonesCuenta(2);
					data="fisica";
					peticionAjax(url,data,msj,div,"#divisa"); 
				break;	
				case "3":
						desabitarBotonesCuenta(2);
						data="fisica";
						peticionAjax(url,data,msj,div,"#divisa"); 
					break;	
				case "4":
						desabitarBotonesCuenta(2);
						data="fisica";
						peticionAjax(url,data,msj,div,"#divisa"); 
					break;	
				case "5":
						desabitarBotonesCuenta(2);
						data="virtual";
						peticionAjax(url,data,msj,div,"#divisa"); 
					break;	
				case "7":
							desabitarBotonesCuenta(2);
							data="virtual";
							peticionAjax(url,data,msj,div,"#divisa"); 
				break;	

				default:
					desabitarBotonesCuenta(2);
					console.log("Formato de cuenta no valido");
					break;
			}
}
/** Modal crear productos */
function peticionAjax(url,datos,msj,div,d) {
	$.ajax({
		type: "POST",
		url: url,
		data:{id: datos},
		beforeSend: function() {
			$(div).html(
				'<div class="alert alert-info text-center msj_margen" >'+msj+'</div>'
			);
		},
		error: function() {
			$(div).html(
				'<div class="alert alert-danger">Oops, Estimado Usuario Ha Ocurrido Un Error<br>Intente Nuevamente </div>'
			);
		},
		success: function(data) {
			presentacionAjax(data,div,d);
		}
	});
}


function presentacionAjax(data,div,d){
	switch (d) {
		case "#banco":
				if(data===-1){
					$(div).html('<div class="alert alert-warning">No existe bancos Disponibles para este producto </div>');
				}else{
					$("#banco").removeAttr("disabled");
					$("#banco").empty().append(data);
					$(div).html('');
				}
			break;
			case "#bancoe":
				if(data===-1){
					$(div).html('<div class="alert alert-warning">No existe bancos Disponibles para este producto </div>');
				}else{
					$("#bancoe").removeAttr("disabled");
					$("#bancoe").empty().append(data);
					$(div).html('');
				}
			break;
		case "#divisa":
			data=$.parseJSON(data);
					if(data.data===-1){
						$(div).html('<div class="alert alert-warning">No existe divisas Disponibles Disponibles para este producto </div>');
					}else{
						$("#divisa").removeAttr("disabled");
						$("#divisa").empty().append(data.data);
						
						$(div).html('');
					}
				break;
				case "#divisae":
					data=$.parseJSON(data);
							if(data.data===-1){
								$(div).html('<div class="alert alert-warning">No existe divisas Disponibles Disponibles para este producto </div>');
							}else{
								$("#divisae").removeAttr("disabled");
								$("#divisae").empty().append(data.data);
								
								$(div).html('');
							}
						break;
	
		default:
			console.log("Ha Ocurrido un Error");
			break;
	}
	
}

function tablaMovimiento() {
	$("#tablaMovimiento").DataTable({
		destroy: true,
		dom: "Bfrtip",
		paging: true,
      	lengthChange: true,
      	searching: true,
      	ordering: true,
      	info: false,
      	autoWidth: true,
		pagingType: "simple",
		responsive: true,
		//displayLength: 6,
		language: {
			"paginate": {
			  "previous": "<",
			  "next": ">"
			}
		},
		buttons: [
			{
				extend: 'excelHtml5',
				text: 'Exportar a Excel',
				className: 'btn btn-success text-center d-none',
				header: true,
				exportOptions: {
					columns: [0, 1, 2, 3, 4, 5],
					orthogonal: 'sort'
				},
				customizeData: function ( data ) {
					for (var i=0; i<data.body.length; i++){
						for (var j=0; j<data.body[i].length; j++ ){
							data.body[i][j] = '\u200C' + data.body[i][j];
						}
					}
				}     
				
			},
			{
				extend: 'csv',
				text: 'Exportar a csv',
				className: 'btn btn-warning text-center d-none',
				header: true,
				exportOptions: {
					columns: [0, 1, 2, 3, 4, 5]
				}
			},
			{
				extend: 'pdf',
				header: true,
				text: 'Exportar a pdf',
				className: 'btn btn-danger text-center d-none',
				exportOptions: {
					columns: [0, 1, 2, 3, 4, 5]
					
				}
			},
			{
				extend: 'print',
				header: true,
				text: 'Imprimir',
				className: 'btn btn-info text-center d-none',
				exportOptions: {
					columns: [0, 1, 2, 3, 4, 5]
					
				}
			},
		],
		ajax: {
			type: "GET",
			dataType: "json",
			url: "index.php?c=app&a=dataTablaMovimiento"
		},
		aoColumns: [
			{
				render: function(data, type, row) {
					var fech = row.fechmovimiento.split(" ");
					var fecha = fech[0]
						.split("/")
						.reverse()
						.join("-");
					return fecha;
				},
				className: "text-center"
			},
			{ data: "nombrebanco", className: "text-center" },
			{ data: "titulocategoria", className: "d-none d-md-none d-lg-table-cell text-center" },
			{ data: "referenciamovimiento", className: "" },
			{ data: "descripcionmovimiento", className: "d-none d-md-none d-lg-table-cell" },
			{
				render: function(data, type, row) {
					return row.montomovimiento;
				},
				className: "text-center"
			},
			{
				render: function(data, type, row) {
					return (
						'<div class="btn-group" role="group" aria-label="Basic example"> <button class="btn detallemov btn-sm" title="Detalle de la cuenta" data-toggle="modal" data-target=".movimiento" data-idmovi=' +
						row.idmovimiento +
						'><i class="fa fa-info"></i></button>' 
					);
				},
				className: "text-center"
			}
		],

		initComplete: function () {

			this.api().columns([0]).every(function () {

				var text = $(this).text();
				var column = this;
				var html = $('<input class="taminput " type="date" name="buscarFecha" id="buscarFechan" onkeypress="return exprePersonal(event)">')
					.appendTo($(column.footer()).empty());
				;
			});

			this.api()
				.columns([1, 2])
				.every(function () {
					var column = this;
					var select = $('<select class="tamselect"> <option value=""> </option></select>')
						.appendTo($(column.footer()).empty())
						.on("change", function () {
							var val = $.fn.dataTable.util.escapeRegex($(this).val());
							column.search(val ? "^" + val + "$" : "", true, false).draw();
						});
					column
						.data()
						.unique()
						.sort()
						.each(function (d, j) {
							select.append('<option value="' + d + '">' + d + "</option>");
						});
				});

				
			this.api().columns([3]).every(function () {

				var text = $(this).text();
				var column = this;
				var html = $('<input class="taminput " type="text" name="buscarReferencia" id="buscarReferencia" onkeypress="return exprePersonal(event) placeholder="' + text + '">')
					.appendTo($(column.footer()).empty());
				;
			});

			this.api().columns([4]).every(function () {

				var text = $(this).text();
				var column = this;
				var html = $('<input class="taminput " type="text" name="buscarDescripcion" id="buscarDescripcion" onkeypress="return exprePersonal(event) placeholder="' + text + '">')
					.appendTo($(column.footer()).empty());
				;
			});


			this.api()
				.columns([5, 6])
				.every(function () {
					var column = this;
					var html = $('<p class="text-center"> - </p>')
						.appendTo($(column.footer()).empty())
				});

			this.api()
				.columns([0, 3, 4])
				.every(function () {
					var column = this;
					var select = $('input', this.footer())
						.on("keyup change", function () {
							if (column.search() !== this.value) {
								column.search(this.value).draw();
							}

						});

				});

			/*Exportacion de archivos*/
			var $buttons = $('.dt-buttons').hide();
			$('#excel').on('click', function() {
				var btnClass = this.id 
				? '.buttons-' + this.id 
				: null;
			 if (btnClass) $buttons.find(btnClass).click(); 
			})
			$('#csv').on('click', function() {
				var btnClass = this.id 
				? '.buttons-' + this.id 
				: null;
			 if (btnClass) $buttons.find(btnClass).click(); 
			})
			$('#pdf').on('click', function() {
				var btnClass = this.id 
				? '.buttons-' + this.id 
				: null;
			 if (btnClass) $buttons.find(btnClass).click(); 
			})
			$('#print').on('click', function() {
				var btnClass = this.id 
				? '.buttons-' + this.id 
				: null;
			 if (btnClass) $buttons.find(btnClass).click(); 
			})
			
		}

	});
}

//***********************************************************************************************************************************
//***********************************************************************************************************************************
function ModalMovimiento(referencia) {
	$.ajax({
		type: "GET",
		url: "index.php?c=app&a=modalMovimiento",
		data: { referencia: referencia },
		success: function(data) {
			$(".movimiento").modal("show");
			$("#dataModal").html(data);
		},
		error: function() {
			console.log("error");
		}
	});
}

//********************************************************************************************************************************
function posiconConsolidada() {
	var cuenta = $("#banco option:selected").text();

	switch (cuenta) {
		case "Banesco":
			$("#cambio").html(
				'<img src="assets/img/banesco.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
		case "Provincial":
			$("#cambio").html(
				'<img src="assets/img/provincial.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
		case "Mercantil":
			$("#cambio").html(
				'<img src="assets/img/mercantil.jpg" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
		case "Venezuela":
			$("#cambio").html(
				'<img src="assets/img/venezuela.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
	}
	$.ajax({
		type: "GET",
		dataType: "text",
		url: "index.php?c=app&a=cuenta",
		data: { cuenta: cuenta },

		success: function(data) {
			$("#consolidada").html(data);
		}
	}); // fin ajax
}

function ingresoEgreso() {
	var cuenta = $("#banco option:selected").text();
	switch (cuenta) {
		case "Banesco":
			$("#cambio").html(
				'<img src="assets/img/banesco.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
		case "Provincial":
			$("#cambio").html(
				'<img src="assets/img/provincial.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
		case "Mercantil":
			$("#cambio").html(
				'<img src="assets/img/mercantil.jpg" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
		case "Venezuela":
			$("#cambio").html(
				'<img src="assets/img/venezuela.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			break;
		case "Todo":
			$("#cambio").html(
				'<label class="input-group-text" for="bancos">Todos</label>'
			);
			break;
	}

	$("#tablaIngreso").DataTable({
		searching: true,
		lengthChange: false,
		ordering: false,
		destroy: true,

		ajax: {
			type: "GET",
			dataType: "json",
			url: "index.php?c=app&a=ingreso",
			data: { banco: cuenta }
		},
		aoColumns: [
			{ data: "fecha" },
			{ data: "descripcion" },
			{ data: "referencia" },
			{ data: "monto" }
		]
	});

	$("#tablaEgreso").DataTable({
		searching: true,
		lengthChange: false,
		ordering: false,
		destroy: true,
		ajax: {
			type: "GET",
			dataType: "json",
			url: "index.php?c=app&a=egreso",
			data: { banco: cuenta }
		},
		aoColumns: [
			{ data: "fecha" },
			{ data: "descripcion" },
			{ data: "referencia" },
			{ data: "monto" }
		]
	});
}

//*********************************************************************************************************************************
function categoria() {
	var cuenta = $("#bancoCategoria option:selected").text();

	switch (cuenta) {
		case "Banesco":
			$("#cambio").html(
				'<img src="assets/img/banesco.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Banesco");
			break;
		case "Provincial":
			$("#cambio").html(
				'<img src="assets/img/provincial.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Provincial");
			break;
		case "Mercantil":
			$("#cambio").html(
				'<img src="assets/img/mercantil.jpg" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Mercantil");
			break;
		case "Venezuela":
			$("#cambio").html(
				'<img src="assets/img/venezuela.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Venezuela");
			break;
	}

	$.ajax({
		type: "GET",
		dataType: "text",
		url: "index.php?c=categoria&a=Categoria",
		data: { cuenta: cuenta },

		success: function(data) {
			$("#categoria").html(data);
		}
	}); // fin ajax

	$.ajax({
		type: "GET",
		url: "index.php?c=principal&a=datosGrafica",
		success: function(data) {
			var datos = $.parseJSON(data);

			var color = Chart.helpers.color;

			var config3 = {
				type: "doughnut",
				data: {
					datasets: [
						{
							data: datos.ingCatsValues,
							backgroundColor: [
								"#4682B4",
								"#1E90FF",
								"#3CB371",
								"#FFA500",
								"#48D1CC"
							],
							label: "Ingresos"
						}
					],
					labels: datos.ingCatsLabels
				},
				options: {
					responsive: true,
					legend: {
						display: true,
						position: "left",
						labels: {
							fontSize: 16
						}
					},
					title: {
						display: false,
						text: "Ingresos por Categoria"
					},
					animation: {
						animateScale: true,
						animateRotate: true
					},
					cutoutPercentage: 60,
					rotation: Math.PI,
					circumference: Math.PI
				}
			};

			var ctx3 = document.getElementById("categoriaGrafica").getContext("2d");
			window.myDoughnut = new Chart(ctx3, config3);
		},
		error: function() {
			console.log("error");
		}
	});
}

//***********************************************************************************************************************************
function cargarCuenta() {
	$("#dataTableCuentas").DataTable({
		destroy: true,
		paging: true,
      	lengthChange: false,
      	searching: false,
      	ordering: false,
      	info: false,
      	autoWidth: false,
      	pagingType: "simple",
      	responsive: true,
		language: {
			"paginate": {
			  "previous": "<",
			  "next": ">"
			}
		},
		ajax: {
			type: "POST",
			dataType: "json",
			url: "index.php?c=app&a=cargarCuentas"
		},
		columns: [
			{ data: "numero" },
			{ data: "nombrebanco" },
			{ data: "fechsaldo", className: "d-none d-md-none d-lg-table-cell" },
			{
				render: function(data, type, row) {
					return row.saldo;
				}
			},
			{
				render: function(data, type, row) {
					if (row.estatu == 1) {
						return '<span class="badge badge-pill badge-success">Activo</span>';
					} else {
						if (row.estatu == 0) {
							return '<span class="badge badge-pill badge-danger">Inactivo</span>';
						}
					}
				}, className: "d-none d-md-none d-lg-table-cell"
			}, 
			{
				render: function(data, type, row) {
					return (
						'<div class="btn-group" role="group" aria-label="Basic example"> <button class="btn detallecuenta" title="Formulario" data-toggle="modal" data-target=".editarCuenta" data-idCuenta="' +
						row.idcuenta +
						'"><i class="fas fa-file-signature"></i></button> </div> &nbsp'+
						'<!--<div class="btn-group" role="group" aria-label="Basic example"> <a class="btn detallecuenta" title="Ver movimientos" href="#" onclick="javascript:recargar();" id="filtrocuenta"><i class="fa fa-info"></i></a>-->'
					);
				}
			}
		],
		initComplete: function () {

		}
	});
}

function recargar(){    
	/// Aqui podemos enviarle alguna variable a nuestro script PHP
	var variable_post="Mi texto recargado";


	/// Invocamos a nuestro script PHP
	$.post("view.movimientos.php", { variable: variable_post }, function(data){
	/// Ponemos la respuesta de nuestro script en el DIV recargado
	$("#movimientohead").html(data);
	});         
}
//***********************************************************************************************************************************
function subCategoria() {
	var cuenta = $("#bancoSubCategoria option:selected").text();

	switch (cuenta) {
		case "Banesco":
			$("#cambio").html(
				'<img src="assets/img/banesco.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Banesco");
			break;
		case "Provincial":
			$("#cambio").html(
				'<img src="assets/img/provincial.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Provincial");
			break;
		case "Mercantil":
			$("#cambio").html(
				'<img src="assets/img/mercantil.jpg" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Mercantil");
			break;
		case "Venezuela":
			$("#cambio").html(
				'<img src="assets/img/venezuela.png" class="img-thumbnail" style="width: 60px; height: 38px;">'
			);
			$("#cambioNombre").html("Banco Venezuela");
			break;
	}

	$.ajax({
		type: "GET",
		dataType: "text",
		url: "index.php?c=app&a=Subcategoria",
		data: { cuenta: cuenta },

		success: function(data) {
			$("#subCategoria").html(data);
		}
	}); // fin ajax

	$.ajax({
		type: "GET",
		url: "index.php?c=app&a=datosGrafica",
		success: function(data) {
			var datos = $.parseJSON(data);
			var color = Chart.helpers.color;
			var config4 = {
				type: "doughnut",
				data: {
					datasets: [
						{
							data: datos.egrCatsValues,
							backgroundColor: [
								"#3CB371",
								"#FFA500",
								"#1E90FF",
								"#4682B4",
								"#48D1CC"
							],
							label: "Egresos"
						}
					],
					labels: datos.egrCatsLabels
				},
				options: {
					responsive: true,
					legend: {
						position: "left",
						labels: {
							fontSize: 16
						}
					},
					title: {
						display: false,
						text: "Egresos por Categoria"
					},
					animation: {
						animateScale: true,
						animateRotate: true
					},
					cutoutPercentage: 60,
					rotation: Math.PI,
					circumference: Math.PI
				}
			};
			var ctx4 = document
				.getElementById("subCategoriaGrafica")
				.getContext("2d");
			window.myDoughnut = new Chart(ctx4, config4);
		},
		error: function() {
			console.log("error");
		}
	});
}

function soloNum(e) {
	tecla = document.all ? e.keyCode : e.which;

	//Tecla de retroceso para borrar, siempre la permite
	if (tecla == 8) {
		return true;
	}

	// Patron de entrada, en este caso solo acepta numeros y letras
	patron = /[z0-9]/;
	tecla_final = String.fromCharCode(tecla);
	return patron.test(tecla_final);
}

function letraNumero(e) {
	tecla = document.all ? e.keyCode : e.which;

	//Tecla de retroceso para borrar, siempre la permite
	if (tecla == 8) {
		return true;
	}

	// Patron de entrada, en este caso solo acepta numeros y letras
	//patron = /[A-Za-z\ ]/;
	patron = /^[a-zA-Z\z0-9\u00A0-\uD7FF\uF900-\uFDCF\uFDF0-\uFFEF\s]+$/;
	tecla_final = String.fromCharCode(tecla);
	return patron.test(tecla_final);
}
function exprePersonal(e){
  tecla = (document.all) ? e.keyCode : e.which;
  if (tecla == 8) {
    return true;
  }
  var patron = /[\w._@]/g;
  tecla_final = String.fromCharCode(tecla);
  return patron.test(tecla_final);
 }


function decimal(e) {
	tecla = document.all ? e.keyCode : e.which;

	//Tecla de retroceso para borrar, siempre la permite
	if (tecla == 8) {
		return true;
	}

	patron = /^[0-9.]+$/;
	tecla_final = String.fromCharCode(tecla);
	return patron.test(tecla_final);
}

function formatNumber(num) {
	//console.log(parseFloat(num).toFixed(2).toLocaleString());
	/*return parseFloat(num)
		.toFixed(2)
		.toLocaleString();*/
	return parseFloat(num)
		.toString()
		.replace(/(\d)(?=(\d{3})+(?!\d))/g, "$1.");
}

function clickChart(evt, ctl, a) {
	var activePoints = ctl.getElementsAtEventForMode(evt, "point", ctl.options);
	var firstPoint = activePoints[0];
	var filter = ctl.data.labels[firstPoint._index];
	var dataset = ctl.data.datasets[firstPoint._datasetIndex].label;
	var value =
		ctl.data.datasets[firstPoint._datasetIndex].data[firstPoint._index];
	//alert(dataset + " -> " + filter + " = " + value);
	window.location.href = "index.php?c=app&a=" + a;
}

function activarCampoCVG(id) {
	if (id.value === "-1") {
		$("#carga").attr("disabled");
		$("#inputc").attr("disabled");
	} else {
		$("#carga").removeAttr("disabled");
		$("#inputc").removeAttr("disabled");
	}
	//console.log(id.value); revisar
}
$(function() {
	$("#formCargarCSV").on("submit", function(e) {
		e.preventDefault();
		var f = $(this);
		var formData = new FormData(document.getElementById("formCargarCSV"));
		formData.append(f.attr("name"), $(this)[0][1].files[0]);
		$.ajax({
			type: "post",
			url: "?c=app&a=cargarCSVSubir",
			dataType: "html",
			data: formData,
			cache: false,
			contentType: false,
			processData: false,
			beforeSend: function() {
				$("#msjSVG").html(
					'<div class="alert alert-info text-center">Por Favor Espere</div>'
				);
			},
			error: function() {
				$("#msjSVG").html(
					'<div class="alert alert-danger text-center">Por Favor Espere</div>'
				);
			},
			success: function(data) {
				$("#msjSVG").html(data);
			}
		});
	});
});
$(function() {
	$("#formCargarCSV2").on("submit", function(e) {
		e.preventDefault();
		var f = $(this);
		var formData = new FormData(document.getElementById("formCargarCSV2"));
		console.log(formData);
		formData.append(f.attr("name"), $(this)[0][0].files[0]);
		$.ajax({
			type: "post",
			url: "?c=app&a=cargarCSVSubir2",
			dataType: "html",
			data: formData,
			cache: false,
			contentType: false,
			processData: false,
			beforeSend: function() {
				$("#msjSVG").html(
					'<div class="alert alert-info text-center">Por Favor Espere</div>'
				);
			},
			error: function() {
				$("#msjSVG").html(
					'<div class="alert alert-danger text-center">Por Favor Espere</div>'
				);
			},
			success: function(data) {
				$("#msjSVG").html(data);
			}
		});
	});
});
//***********************************************************************************************************************************/
/********Limpiar Formulario  cuentas */
function LimpiarFC(){
	$("#formulario")[0].reset();
	desabitarBotonesCuenta(1);
	$("#cn").html("");
	$("#ce").html("");
}

/********Limpiar Formulario cuenta */
//  -------------- abrir modal editar cuenta ------------------------------------------//
$('.editarCuenta').on('show.bs.modal', function (e) {
	var rowid = $(e.relatedTarget).data('idcuenta');
	$("#formularioe").prop("disabled", true);
	$.ajax({
		type : 'post',
		url : '?c=app&a=modificarProductos',
		data :  'id='+ rowid,
		beforeSend: function(){
			$(".po").html('<div class="alert alert-cargador text-center">Consultando Orden<br><img src="assets/img/loader.gif"  class="img-fluid"></div>');
		},
		error: function() {
			$(".po").html('<div class="alert alert-danger">Oops, Estimado Usuario Ha Ocurrido Un Error<br>Intente Nuevamente </div>');
		},
		success : function(data){
			//$("#data").html(data);
			//$("#contenido").css("display", "block");
			RespEditarCuenta(data);
			$("#id").val(rowid);
		}
	});
 });
 function RespEditarCuenta(data){
	 console.log(data);
	 data=JSON.parse(data);
	 switch (data.resp) {
		case 1:
			$("#contenido").css("display", "block");
			$("#tipoCuentaE").empty().append(data.p);
			$("#bancoe").empty().append(data.b);
			$("#divisae").empty().append(data.d);
			$("#numCuentae").val(data.n);
			$("#montoCuentae").val(data.s);
			var codigo =$("#bancoe option:selected").data('cod');
			var codigo2 =$("#divisae option:selected").data('cod');
			$("#codigoBe").val(codigo);
			$("#tce").html(codigo);
			$("#tse").html(codigo2);
			var c =$("#tipoCuentaE option:selected").val();
			maskSelector(c);
			if(c==="3"){
				$('#tipoCuentaE option:not(:selected)').attr('disabled', true);
			}else{
				$("#tipoCuentaE option[value='3']").remove();
			}
		break;
		case -1:
			$("#contenido").css("display", "none");
			$("#ce").html('<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Faltan Datos</span></div>');	 
		break;
	    case -2:
			$("#contenido").css("display", "none");
			$("#ce").html('<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Error Cuenta no Encontrada</span></div>');	 
		break;
		case -3:
			$("#contenido").css("display", "none");
			$("#ce").html('<div class="alert alert-danger text-center msj_margen" ><span> <i class="fas fa-exclamation-triangle" style="color: red;"></i> Ha ocurrido un error al consultar Maestros</span></div>');	 
		break;
		default:
			console.log("no se que hacer");
		break;
	 }
 }
 function maskSelector(codigo){
	switch (codigo) {
		case "1":
			//$("#numCuenta").mask("99-9999-9999999999");
			$('#numCuentae').attr('maxlength', 16);
			$('#numCuentae').attr('minlength', 16);
			break;
		case "2":
			//$("#numCuenta").mask("9999-9999-9999-9999");
			$('#numCuentae').attr('maxlength', 16);
			$('#numCuentae').attr('minlength', 16);
				break;
		case "3":
			//$("#numCuenta").mask("9999-9999");
			$('#numCuentae').attr('maxlength', 8);
			$('#numCuentae').attr('minlength', 8);
				break;
		case "4":
			//$("#numCuenta").mask("99999999");
			$('#numCuentae').attr('maxlength', 8);
			$('#numCuentae').attr('minlength', 8);
				break;
		}

 }
 function maskSelector2(codigo){
	switch (codigo) {
		case "1":
			//$("#numCuenta").mask("99-9999-9999999999");
			$('#numCuenta').attr('maxlength', 16);
			$('#numCuenta').attr('minlength', 16);
			break;
		case "2":
			//$("#numCuenta").mask("9999-9999-9999-9999");
			$('#numCuenta').attr('maxlength', 16);
			$('#numCuenta').attr('minlength', 16);
				break;
		case "3":
			//$("#numCuenta").mask("9999-9999");
			$('#numCuenta').attr('maxlength', 8);
			$('#numCuenta').attr('minlength', 8);
				break;
		case "4":
			//$("#numCuenta").mask("99999999");
			$('#numCuenta').attr('maxlength', 8);
			$('#numCuenta').attr('minlength', 8);
				break;
		}

 }
 function productosSelectEditar(id){
	$("#formularioe").removeAttr("disabled");
	var data;
	var div="#ce";
	var url="index.php?c=app&a=consultarMaestros";
	var msj="Consultando Bancos...";

			switch (id.value) {
				case "1":
					data=1;
					peticionAjax(url,data,msj,div,"#bancoe"); 
					maskSelector(1);
					$('#numCuentae').val('');
				break;
				case "2":
					data=1;
					peticionAjax(url,data,msj,div,"#bancoe"); 
					maskSelector(2);
					$('#numCuentae').val('');
				break;
				case "4":
					data=1;
					peticionAjax(url,data,msj,div,"#bancoe"); 
					maskSelector(4);
					$('#numCuentae').val('');
				break;				
				default:
					desabitarBotonesCuenta(1);
					break;
			}
}
function bancosSelectEditar(id){
	$("#formularioe").removeAttr("disabled");
	var data;
	var div="#ce";
	var url="index.php?c=app&a=consultarMaestrosD";
	var msj="Consultando Divisa...";
			switch (id.value) {
				case "1":
					desabitarBotonesCuenta(2);
					data="fisica";
					peticionAjax(url,data,msj,div,"#divisae"); 
				break;	
				case "2":
					desabitarBotonesCuenta(2);
					data="fisica";
					peticionAjax(url,data,msj,div,"#divisae"); 
				break;	
				case "3":
						desabitarBotonesCuenta(2);
						data="fisica";
						peticionAjax(url,data,msj,div,"#divisae"); 
					break;	
				case "4":
						desabitarBotonesCuenta(2);
						data="fisica";
						peticionAjax(url,data,msj,div,"#divisae"); 
					break;	
				case "5":
						desabitarBotonesCuenta(2);
						data="virtual";
						peticionAjax(url,data,msj,div,"#divisae"); 
					break;	
				case "7":
							desabitarBotonesCuenta(2);
							data="virtual";
							peticionAjax(url,data,msj,div,"#divisae"); 
				break;
			}
}
function divisaSelectEditar(){
	$("#formularioe").removeAttr("disabled");	
	var codigo =$("#bancoe option:selected").data('cod');
	var codigo2 =$("#divisae option:selected").data('cod');
	$("#numCuentae").removeAttr("disabled");
	$("#montoCuentae").removeAttr("disabled");
	$("#codigoBe").val(codigo);
	$("#tce").html(codigo);
	$("#tse").html(codigo2);
}
//  -------------- productos select editar------------------------------------------//º

// ------------------------------- Dashboard -------------------------------------- //

/*Graficos*
var popCanvas = $("#popChart");
var popCanvas = document.getElementById("popChart");
var popCanvas = document.getElementById("popChart").getContext("2d");

var pieChart = new Chart(popCanvas, {
	type: 'pie',
	data: {
	  labels: ["Pendiente", "Conciliado"],
	  datasets: [{
		label:'Population',
		data: [1379302771, 1228193591],
		backgroundColor: [
			'#ff9900',
			'#3399ff'	
		]
	  }]
	},
	options: {
        responsive: true,
    }
});*/

