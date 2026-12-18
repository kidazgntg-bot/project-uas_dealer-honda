<?php

namespace App\Controllers;

use App\Models\MotorModel;

class Motor extends CrudController
{
    protected string $route        = 'motor';
    protected string $judul        = 'Stok Motor';
    protected string $judulTunggal = 'Motor';
    protected array $searchable    = ['kode_motor', 'model', 'warna'];

    public function __construct()
    {
        $this->model   = new MotorModel();
        $this->fields  = [
            'kode_motor' => ['label' => 'Kode Motor', 'type' => 'text', 'rules' => 'required|max_length[30]|is_unique[motor.kode_motor,id,{id}]'],
            'model'      => ['label' => 'Model', 'type' => 'text', 'rules' => 'required|max_length[100]'],
            'tipe'       => ['label' => 'Tipe', 'type' => 'select', 'rules' => 'required|in_list[matic,bebek,sport]',
                             'options' => ['matic' => 'Matic', 'bebek' => 'Bebek', 'sport' => 'Sport']],
            'warna'      => ['label' => 'Warna', 'type' => 'text', 'rules' => 'required|max_length[40]'],
            'harga'      => ['label' => 'Harga On The Road (Rp)', 'type' => 'number', 'rules' => 'required|numeric|greater_than[0]|less_than[10000000000]'],
            'stok'       => ['label' => 'Stok Unit', 'type' => 'number', 'rules' => 'required|is_natural|less_than[100000]'],
        ];
        $this->columns = [
            'kode_motor' => ['label' => 'Kode', 'format' => 'text'],
            'model'      => ['label' => 'Model', 'format' => 'text'],
            'tipe'       => ['label' => 'Tipe', 'format' => 'badge'],
            'warna'      => ['label' => 'Warna', 'format' => 'text'],
            'harga'      => ['label' => 'Harga OTR', 'format' => 'rupiah'],
            'stok'       => ['label' => 'Stok', 'format' => 'angka'],
        ];
    }

    protected function alasanTidakBisaHapus(int $id): ?string
    {
        if (\Config\Database::connect()->table('penjualan')->where('motor_id', $id)->countAllResults() > 0) {
            return 'Motor tidak dapat dihapus karena sudah tercatat pada penjualan. Ubah stoknya menjadi 0 bila unit sudah tidak dijual.';
        }

        return null;
    }
}
