$(document).ready(function() {
		$('#formLogin').submit(function(e) {
			e.preventDefault();
			var informacion=$('#formLogin').serialize();
			var metodo=$('#formLogin').attr('method');
			var peticion=$('#formLogin').attr('action');
			$.ajax({
			type: metodo,
			url: peticion,
			data:informacion,
			beforeSend: function(){
				$(".msj").html('<p class="text-center alert alert-info">Cargando...</p>');
			},
			error: function() {
				$(".msj").html('<p class="text-center alert alert-danger">Ha Ocurrido un Error</p>');
			},
			success: function (data) {
				$(".msj").html(data);
				
			}
		});
	});
});