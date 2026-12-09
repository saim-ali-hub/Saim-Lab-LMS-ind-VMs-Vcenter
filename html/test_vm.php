<?php

require_once '/var/www/html/config/functions.php';

$username = 'saim.ali';

$tests = [
    'lab201.json',
    'lab407.json',
    'lab501.json',
    'lab502.json',
    'lab904.json'
];

foreach ($tests as $lab) {

    $vmName = getVmName($username, $lab);

    echo $lab . " => " . ($vmName ?? 'FAILED') . "<br>";
}
?>
