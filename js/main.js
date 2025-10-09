  // ========== 🔹 DATA AWAL (LOCALSTORAGE) 🔹 ==========
  let stokBarang = JSON.parse(localStorage.getItem("stokBarang")) || [
    { id: 1, nama: "Cumi Segar", namaA: "Cumi Segar", namaB: "Cumi Segar", namaC: "Cumi Segar", tipe: "wajib", stokA: 20, stokB: 15, stokC: 10, gambar: "" },
    { id: 2, nama: "Minyak Goreng", namaA: "Minyak Goreng", namaB: "Minyak Goreng", namaC: "Minyak Goreng", tipe: "wajib", stokA: 30, stokB: 25, stokC: 20, gambar: "" },
    { id: 3, nama: "Bumbu Marinasi", namaA: "Bumbu Marinasi", namaB: "Bumbu Marinasi", namaC: "Bumbu Marinasi", tipe: "wajib", stokA: 10, stokB: 10, stokC: 5, gambar: "" }
  ];

  stokBarang = stokBarang.map(b => ({
    ...b,
    namaA: b.namaA ?? b.nama,
    namaB: b.namaB ?? b.nama,
    namaC: b.namaC ?? b.nama
  }));

  const tabelA = document.getElementById("tabelCabangA");
  const tabelB = document.getElementById("tabelCabangB");
  const tabelC = document.getElementById("tabelCabangC");

  function renderSemuaCabang() {
    renderTabel(tabelA, "A");
    renderTabel(tabelB, "B");
    renderTabel(tabelC, "C");
  }

  function renderTabel(target, cabang) {
    target.innerHTML = "";
    let wajib = stokBarang.filter(b => b.tipe === "wajib");
    wajib.forEach((b, i) => {
      const stokKey = `stok${cabang}`;
      const namaKey = `nama${cabang}`;
      const displayName = b[namaKey] ?? "";
      const stokValue = b[stokKey] ?? 0;
      const gambarHTML = b.gambar
        ? `<img src="${b.gambar}" class="img-thumb">`
        : `<span class="text-muted">—</span>`;

      if (displayName.trim() !== "") {
        target.innerHTML += `
          <tr id="row-${cabang}-${b.id}">
            <td>${i + 1}</td>
            <td id="cell-name-${cabang}-${b.id}">${displayName}</td>
            <td>${gambarHTML}</td>
            <td><input type="number" min="0" value="${stokValue}" id="stok-${cabang}-${b.id}" disabled /></td>
            <td>
              <button class="btn btn-sm btn-warning me-1" onclick="editStok(${b.id}, '${cabang}')">Edit</button>
              <button class="btn btn-sm btn-danger" onclick="hapusBarang(${b.id})">Hapus</button>
            </td>
          </tr>
        `;
      }
    });
  }

  // ========== 🔹 EDIT STOK 🔹 ==========
  function editStok(id, cabang) {
    const barang = stokBarang.find(b => b.id === id);
    const row = document.getElementById(`row-${cabang}-${id}`);
    const stokKey = `stok${cabang}`;
    const namaKey = `nama${cabang}`;

    row.innerHTML = `
      <td>—</td>
      <td><input type="text" id="editNama-${cabang}-${id}" class="form-control form-control-sm" value="${barang[namaKey]}"></td>
      <td><span class="text-muted">Tidak bisa ubah gambar di sini</span></td>
      <td><input type="number" id="editStok-${cabang}-${id}" class="form-control form-control-sm text-center" value="${barang[stokKey]}" min="0"></td>
      <td>
        <button class="btn btn-sm btn-success me-1" onclick="simpanEdit(${id}, '${cabang}')">Simpan</button>
        <button class="btn btn-sm btn-secondary" onclick="batalEdit()">Batal</button>
      </td>
    `;
  }

  function simpanEdit(id, cabang) {
    const barang = stokBarang.find(b => b.id === id);
    const stokKey = `stok${cabang}`;
    const namaKey = `nama${cabang}`;
    const namaBaru = document.getElementById(`editNama-${cabang}-${id}`).value.trim();
    const stokBaru = Number(document.getElementById(`editStok-${cabang}-${id}`).value);
    if (!namaBaru) return alert("Nama barang tidak boleh kosong!");

    barang[namaKey] = namaBaru;
    barang[stokKey] = stokBaru;
    localStorage.setItem("stokBarang", JSON.stringify(stokBarang));
    renderSemuaCabang();
  }

  function batalEdit() {
    renderSemuaCabang();
  }

  // ========== 🔹 TAMBAH BARANG BARU 🔹 ==========
  document.getElementById("btnSimpanBarang").addEventListener("click", () => {
    const nama = document.getElementById("namaBarangBaru").value.trim();
    const stokAwal = Number(document.getElementById("stokBarangBaru").value);
    const cabang = document.getElementById("cabangTujuan").value;
    const fileInput = document.getElementById("gambarBarangBaru");
    const file = fileInput.files[0];

    if (!nama) return alert("Nama barang tidak boleh kosong!");
    if (isNaN(stokAwal) || stokAwal < 0) return alert("Masukkan stok awal yang valid!");

    const reader = new FileReader();
    reader.onload = () => {
      const barangBaru = {
        id: Date.now(),
        nama,
        namaA: "",
        namaB: "",
        namaC: "",
        tipe: "wajib",
        stokA: 0,
        stokB: 0,
        stokC: 0,
        gambar: reader.result || ""
      };

      if (cabang === "semua") {
        barangBaru.namaA = barangBaru.namaB = barangBaru.namaC = nama;
        barangBaru.stokA = barangBaru.stokB = barangBaru.stokC = stokAwal;
      } else {
        barangBaru[`nama${cabang}`] = nama;
        barangBaru[`stok${cabang}`] = stokAwal;
      }

      stokBarang.push(barangBaru);
      localStorage.setItem("stokBarang", JSON.stringify(stokBarang));

      document.getElementById("namaBarangBaru").value = "";
      document.getElementById("stokBarangBaru").value = "";
      document.getElementById("gambarBarangBaru").value = "";
      document.getElementById("cabangTujuan").value = "semua";

      const modalEl = document.getElementById("modalTambah");
      const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
      modal.hide();
      setTimeout(() => {
        document.querySelectorAll(".modal-backdrop").forEach(el => el.remove());
        document.body.classList.remove("modal-open");
        document.body.style.overflow = "";
        document.body.style.paddingRight = "";
      }, 300);

      renderSemuaCabang();
    };

    if (file) reader.readAsDataURL(file);
    else reader.onload();
  });

  function hapusBarang(id) {
    if (confirm("Yakin ingin menghapus barang ini dari semua cabang?")) {
      stokBarang = stokBarang.filter(b => b.id !== id);
      localStorage.setItem("stokBarang", JSON.stringify(stokBarang));
      renderSemuaCabang();
    }
  }

  renderSemuaCabang();

  // ========== 🔹 OMSET ADMIN 🔹 ==========
if (document.title.includes("Omset")) {
  let dataOmset = JSON.parse(localStorage.getItem("dataOmset")) || [];

  function renderOmsetHarian() {
    const cabangList = ["A", "B", "C"];
    const today = new Date().toISOString().split("T")[0];
    cabangList.forEach(c => {
      const data = dataOmset.find(o => o.tanggal === today && o.cabang === c);
      document.getElementById(`tanggal${c}`).textContent = `Tanggal: ${today}`;
      document.getElementById(`omset${c}`).textContent = data
        ? `Rp ${data.total.toLocaleString("id-ID")}`
        : "Rp 0";
    });
  }

  function renderRiwayatOmset() {
    const container = document.getElementById("riwayatOmset");
    container.innerHTML = "";
    if (!dataOmset.length) {
      container.innerHTML = `<p class="text-muted">Belum ada riwayat omset.</p>`;
      return;
    }

    // Kelompokkan berdasarkan tanggal
    const grouped = {};
    dataOmset.forEach(o => {
      if (!grouped[o.tanggal]) grouped[o.tanggal] = [];
      grouped[o.tanggal].push(o);
    });

    Object.keys(grouped).sort((a,b)=>b.localeCompare(a)).forEach(tgl => {
      const totalHarian = grouped[tgl].reduce((acc, o) => acc + o.total, 0);
      container.innerHTML += `
        <div class="card mb-3 shadow-sm">
          <div class="card-header bg-light fw-bold">
            ${tgl} — Total Omset: Rp ${totalHarian.toLocaleString("id-ID")}
          </div>
          <div class="card-body">
            ${grouped[tgl].map(o => `
              <div class="d-flex justify-content-between border-bottom py-1">
                <span>Cabang ${o.cabang}</span>
                <span>Rp ${o.total.toLocaleString("id-ID")}</span>
              </div>
            `).join("")}
          </div>
        </div>
      `;
    });
  }

  renderOmsetHarian();
  renderRiwayatOmset();
}
