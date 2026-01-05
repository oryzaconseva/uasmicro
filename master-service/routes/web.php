<?php

/** @var \Laravel\Lumen\Routing\Router $router */

$router->get('/', function () use ($router) {
    return "Service Master (Adit) Ready! Lumen v" . $router->app->version();
});

// Jalur Khusus API
$router->group(['prefix' => 'api'], function () use ($router) {
    $router->get('/locations', 'MasterController@getLocations');
    $router->get('/categories', 'MasterController@getCategories');
});
