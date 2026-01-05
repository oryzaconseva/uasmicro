<?php
namespace App\Http\Controllers;

use App\Models\Location;
use App\Models\Category;
use Illuminate\Http\Request;

class MasterController extends Controller {

    public function getLocations() {
        $data = Location::all();
        return response()->json([
            'success' => true,
            'message' => 'Data Lokasi PNP',
            'data' => $data
        ], 200);
    }

    public function getCategories() {
        $data = Category::all();
        return response()->json([
            'success' => true,
            'message' => 'Data Kategori Barang',
            'data' => $data
        ], 200);
    }
}
