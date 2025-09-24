# School Facility Management

A Clarity smart contract that enables comprehensive building operations management for educational facilities. The system handles maintenance scheduling, energy consumption monitoring, safety compliance tracking, and space utilization analytics - all through blockchain-based record keeping.

## What It Does

Facility managers can register buildings with capacity and area specifications, schedule and track maintenance tasks with priority levels, record utility consumption across multiple resource types, and maintain safety compliance records with inspector attribution.

## Core Features

The contract automatically calculates space utilization percentages based on occupancy versus capacity, maintains completion timestamps for maintenance tasks, and provides comprehensive energy cost tracking. Safety compliance includes automated next-check scheduling and detailed inspector notes.

## Technical Notes 

Implemented using five primary data maps with automatic ID generation and referential integrity. Utilization rates are calculated in real-time using Clarity's arithmetic operations. The architecture supports multiple facilities per deployment and maintains historical records for trend analysis.
