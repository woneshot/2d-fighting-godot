<div align="center">
  <img src="icon.svg" width="88" alt="2D Fighting Game icon">
  <h1>2D Fighting Game Prototype</h1>
  <p><strong>A Godot 4 fighting-game prototype focused on clean combat logic and responsive controls</strong><br/>
  <em>Прототип 2D файтинга на Godot 4 с упором на боевую логику и отзывчивое управление</em></p>
  <p>
    <img src="https://img.shields.io/badge/Godot-4.6-478CBF?logo=godotengine&logoColor=white" alt="Godot 4.6">
    <img src="https://img.shields.io/badge/GDScript-2D-355570" alt="GDScript 2D">
    <img src="https://img.shields.io/badge/Genre-Fighting%20Game-DC2626" alt="Fighting game">
    <img src="https://img.shields.io/badge/Status-WIP-yellow" alt="WIP">
  </p>
</div>

## Overview · Обзор

A work-in-progress 2D fighting game prototype built in **Godot 4.6** with GDScript. The project demonstrates state-driven character logic, collision-based combat and frame-synchronized feedback.

Незавершённый прототип 2D файтинга на **Godot 4.6** и GDScript. Проект демонстрирует логику персонажа на состояниях, бой через hitbox/hurtbox и синхронизацию эффектов с анимациями.

## Features · Возможности

- **State machine** — Idle, Walk, Attack, Block and HitStun transitions  
  *Машина состояний — переходы Idle, Walk, Attack, Block и HitStun*
- **Combat logic** — hitboxes and hurtboxes for accurate hit detection  
  *Боевая логика — hitbox и hurtbox для точного определения попаданий*
- **Input buffering** — basic handling for fast sequential inputs  
  *Буферизация ввода — обработка быстрых последовательных нажатий*
- **VFX and SFX** — visual and sound effects synced with animation frames  
  *VFX и SFX — визуальные и звуковые эффекты, привязанные к кадрам анимации*
- **Extensible character logic** — structure prepared for combos and abilities  
  *Расширяемая логика персонажа — задел под комбо и способности*

## Run · Запуск

Open `project.godot` in **Godot 4.6** and press `F5`, or run:

```bash
godot --path .
```

## Status · Статус

Prototype / work in progress. Next steps: combo system, cancel windows and stronger AI opponents.

Прототип в разработке. Следующие шаги: система комбо, окна отмены и более сильный AI противников.
