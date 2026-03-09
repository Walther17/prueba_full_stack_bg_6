document.addEventListener("DOMContentLoaded", function () {

    function loadInfo() {
        $.ajax({
            url: '/api/clientes',
            method: 'GET',
            success: function (resp) {
                console.log("resp: ", resp)
                renderInfo(resp)
            },
            error: function (err) {
                console.log("err: ", err)
            }
        })
    }

    loadInfo();

    function renderInfo(data) {
        let rows = ''
        if (data == null || data == []) {
            rows = `<tr>
                < th scope = "row" > No se encontraron registros</th >
        </tr > `
        } else {
            data.forEach(x => {
                rows += `<tr>
                          <th scope="row">${x.clienteId}</th>
                          <td>${x.identificacion}</td>
                          <td>${x.nombres} ${x.apellidos}</td>
                          <td>${x.correo}</td>
                          <td>${x.telefono}</td>
                          <td>${x.estado == 1 ? 'ACTIVO' : 'INACTIVO'}</td>
                          <td>${x.fechaCreacion}</td>
                          <td><button type="button" class="btn btn-success">Edit</button></td>
                          <button type="button" class="btn btn-danger" deleteRow(${x})>Danger</button>
                        </tr>`
            })
        }
        $("#tableCliente tbody").html(rows);
        //document.querySelector("#tablaUsuarios tbody").innerHTML = rows;
    }
    function newClienteAjax() {
        const data = {
            identificacion: document.getElementById("identificacion").value,
            nombres: document.getElementById("nombres").value,
            apellidos: document.getElementById("apellidos").value,
            correo: document.getElementById("email").value,
            telefono: document.getElementById("telefono").value
        };
        console.log("data: ", data)
        $.ajax({
            url: '/api/cliente',
            method: 'POST',
            data: data,
            success: function (resp) {
                console.log("resp: ", resp)
                renderInfo(resp)
            },
            error: function (err) {
                console.log("err: ", err)
            }
        })
    }
    document.getElementById("btnSaveCliente").addEventListener("click", function () {
        if (!validForm()) return;
        newClienteAjax();
    });

    function validForm() {
        const campos = {
            identificacion: { min: 10, mensaje: "La identificación debe tener al menos 10 caracteres." },
            nombres: { min: 5, mensaje: "El nombre debe tener al menos 5 caracteres." },
            apellidos: { min: 5, mensaje: "Los apellidos deben tener al menos 5 caracteres." },
            email: { tipo: "email", mensaje: "Ingrese un correo electrónico válido." },
            telefono: { min: 10, mensaje: "El teléfono debe tener al menos 10 dígitos." }
        };

        let vacios = 0;

        for (let id in campos) {
            const element = document.getElementById(id);
            if (!element) {
                alert(`No se encontró el campo: ${id}`);
                return false;
            }

            const valor = element.value.trim();

            if (valor === '') {
                vacios++;
                continue;
            }

            if (campos[id].tipo === "email") {
                const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                if (!emailRegex.test(valor)) {
                    alert(campos[id].mensaje);
                    element.focus();
                    return false;
                }
            } else {
                if (valor.length < campos[id].min) {
                    alert(campos[id].mensaje);
                    element.focus();
                    return false;
                }
                if (id === "telefono" && !/^\d+$/.test(valor)) {
                    alert("El teléfono solo debe contener números.");
                    element.focus();
                    return false;
                }
            }
        }

        if (vacios === Object.keys(campos).length) {
            alert("Todos los campos están vacíos. Complete al menos uno.");
            return false;
        }

        return true;
    }


    function deleteAjax() {
        $.ajax({
            url: '/api/cliente',
            method: 'DELETE',
            success: function (resp) {
                console.log("resp: ", resp)
                renderInfo(resp)
            },
            error: function (err) {
                console.log("err: ", err)
            }
        })
    }

    function deleteRow(row) {
        const modal = $("exampleModal2");
        const modalInstance = new bootstrap.Modal();
        modalInstance.show();
        //$('#exampleModal2').modal('show');
    }
});