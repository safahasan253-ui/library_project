<?php

namespace App\Http\Controllers;

use App\Models\Category;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    public function index(Request $request)
{
    $request->validate([
    'search' => 'nullable|string|max:255',
]);
    $search = $request->query('search');

    $categories = Category::query()
        ->when($search, function ($query) use ($search) {
            $query->where('name', 'like', '%' . $search . '%');
        })
        ->get();

    return response()->json([
        'status' => true,
        'data' => $categories
    ]);
}



    public function store(Request $request)
{
    $request->validate([
        'name' => 'required|string|unique:categories,name'
    ]);

    $category = Category::create([
        'name' => $request->name
    ]);

    return response()->json([
        'status' => true,
        'message' => 'Category created successfully',
        'data' => $category
    ], 201);
}

    
    public function show(Category $category)
{
    return response()->json([
        'status' => true,
        'data' => $category
    ]);
}

    public function update(Request $request, Category $category)
{
    $request->validate([
        'name' => 'required|string|unique:categories,name,' . $category->id
    ]);

    $category->update([
        'name' => $request->name
    ]);

    return response()->json([
        'status' => true,
        'message' => 'Category updated successfully',
        'data' => $category
    ]);
}

    public function destroy(Category $category)
{
    $category->delete();

    return response()->json([
        'status' => true,
        'message' => 'Category deleted successfully'
    ]);
}
}
