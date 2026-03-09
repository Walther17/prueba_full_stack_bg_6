document.addEventListener("DOMContentLoaded", function () {

    function loadInfo() {
        $.ajax({
            url: '/api/users',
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
                          <th scope="row">${x.id}</th>
                          <td>${x.username}</td>
                          <td>${x.email}</td>
                          <td>${x.phone}</td>
                          <td><button type="button" class="btn btn-success">Edit</button></td>
                          <button type="button" class="btn btn-danger" deleteRow(${x})>Danger</button>
                        </tr>`
            })
        }

        const tbodyU = $("#tableUser tbody");
        console.log(tbodyU);
        $("#tableUser tbody").html(rows);
        //document.querySelector("#tablaUsuarios tbody").innerHTML = rows;
    }
    
        function confirmDeleteRow(data) {
         }

    function deleteAjax() {
        $.ajax({
            url: '/api/users',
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