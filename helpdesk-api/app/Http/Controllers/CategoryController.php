<?php
 
namespace App\Http\Controllers;
 
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
 
class CategoryController extends Controller
{
    // GET /api/categories — ambil semua kategori
    public function index(): JsonResponse
    {
        $categories = Category::where('is_active', true)->get();
        return response()->json(['data' => $categories], 200);
    }
 
    // POST /api/categories — buat kategori baru
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name'        => 'required|string|max:100|unique:categories',
            'description' => 'nullable|string',
        ]);
 
        $category = Category::create($validated);
        return response()->json(['data' => $category], 201);
    }
    // GET /api/categories/{id} — detail satu kategori
    public function show(Category $category): JsonResponse
    {
        return response()->json(['data' => $category], 200);
    }
 
    // PUT /api/categories/{id} — update kategori
    public function update(Request $request, Category $category): JsonResponse
    {
        $validated = $request->validate([
            'name'        => 'sometimes|string|max:100|unique:categories,name,'.$category->id,
            'description' => 'nullable|string',
            'is_active'   => 'sometimes|boolean',
        ]);
 
        $category->update($validated);
        return response()->json(['data' => $category], 200);
    }
 
    // DELETE /api/categories/{id} — hapus kategori
    public function destroy(Category $category): JsonResponse
    {
        $category->delete();
        return response()->json(null, 204);
    }
}
 