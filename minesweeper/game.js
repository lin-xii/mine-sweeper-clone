const GRID_WIDTH = 9;
const GRID_HEIGHT = 9;
const MINE_COUNT = 10;

let grid = [];
let gameState = 'playing';
let flagsPlaced = 0;
let revealedCount = 0;

function initGame() {
    gameState = 'playing';
    flagsPlaced = 0;
    revealedCount = 0;
    grid = [];
    
    document.getElementById('status').textContent = '游戏中...';
    document.getElementById('status').className = 'status playing';
    document.getElementById('mines-count').textContent = MINE_COUNT;
    document.getElementById('flags-count').textContent = flagsPlaced;
    
    createGrid();
    placeMines();
    calculateNumbers();
    renderGrid();
}

function createGrid() {
    for (let y = 0; y < GRID_HEIGHT; y++) {
        grid[y] = [];
        for (let x = 0; x < GRID_WIDTH; x++) {
            grid[y][x] = {
                isMine: false,
                neighborMines: 0,
                isRevealed: false,
                isFlagged: false
            };
        }
    }
}

function placeMines() {
    let minesToPlace = MINE_COUNT;
    while (minesToPlace > 0) {
        const x = Math.floor(Math.random() * GRID_WIDTH);
        const y = Math.floor(Math.random() * GRID_HEIGHT);
        if (!grid[y][x].isMine) {
            grid[y][x].isMine = true;
            minesToPlace--;
        }
    }
}

function calculateNumbers() {
    for (let y = 0; y < GRID_HEIGHT; y++) {
        for (let x = 0; x < GRID_WIDTH; x++) {
            if (!grid[y][x].isMine) {
                let count = 0;
                for (let dy = -1; dy <= 1; dy++) {
                    for (let dx = -1; dx <= 1; dx++) {
                        if (dx === 0 && dy === 0) continue;
                        const nx = x + dx;
                        const ny = y + dy;
                        if (nx >= 0 && nx < GRID_WIDTH && ny >= 0 && ny < GRID_HEIGHT) {
                            if (grid[ny][nx].isMine) count++;
                        }
                    }
                }
                grid[y][x].neighborMines = count;
            }
        }
    }
}

function renderGrid() {
    const gridElement = document.getElementById('grid');
    gridElement.innerHTML = '';
    
    for (let y = 0; y < GRID_HEIGHT; y++) {
        for (let x = 0; x < GRID_WIDTH; x++) {
            const cell = document.createElement('div');
            cell.className = 'cell';
            cell.dataset.x = x;
            cell.dataset.y = y;
            
            const cellData = grid[y][x];
            
            if (cellData.isFlagged) {
                cell.classList.add('flagged');
                cell.textContent = 'F';
            } else if (cellData.isRevealed) {
                cell.classList.add('revealed');
                if (cellData.isMine) {
                    cell.classList.add('mine');
                    cell.textContent = 'X';
                } else if (cellData.neighborMines > 0) {
                    cell.classList.add('number-' + cellData.neighborMines);
                    cell.textContent = cellData.neighborMines;
                }
            }
            
            cell.addEventListener('click', () => handleLeftClick(x, y));
            cell.addEventListener('contextmenu', (e) => {
                e.preventDefault();
                handleRightClick(x, y);
            });
            
            gridElement.appendChild(cell);
        }
    }
}

function handleLeftClick(x, y) {
    if (gameState !== 'playing' || grid[y][x].isFlagged || grid[y][x].isRevealed) return;
    revealCell(x, y);
    checkWinCondition();
}

function handleRightClick(x, y) {
    if (gameState !== 'playing' || grid[y][x].isRevealed) return;
    
    if (grid[y][x].isFlagged) {
        grid[y][x].isFlagged = false;
        flagsPlaced--;
    } else {
        grid[y][x].isFlagged = true;
        flagsPlaced++;
    }
    
    document.getElementById('flags-count').textContent = flagsPlaced;
    renderGrid();
}

function revealCell(x, y) {
    if (x < 0 || x >= GRID_WIDTH || y < 0 || y >= GRID_HEIGHT) return;
    if (grid[y][x].isRevealed || grid[y][x].isFlagged) return;
    
    grid[y][x].isRevealed = true;
    revealedCount++;
    
    if (grid[y][x].isMine) {
        gameOver(false);
        return;
    }
    
    if (grid[y][x].neighborMines === 0) {
        for (let dy = -1; dy <= 1; dy++) {
            for (let dx = -1; dx <= 1; dx++) {
                revealCell(x + dx, y + dy);
            }
        }
    }
    
    renderGrid();
}

function checkWinCondition() {
    const totalCells = GRID_WIDTH * GRID_HEIGHT;
    const safeCells = totalCells - MINE_COUNT;
    
    if (revealedCount >= safeCells) {
        gameOver(true);
    }
}

function gameOver(won) {
    if (won) {
        gameState = 'won';
        document.getElementById('status').textContent = '恭喜你，赢了！';
        document.getElementById('status').className = 'status won';
    } else {
        gameState = 'lost';
        document.getElementById('status').textContent = '游戏结束，踩到地雷了！';
        document.getElementById('status').className = 'status lost';
        
        // Reveal all mines
        for (let y = 0; y < GRID_HEIGHT; y++) {
            for (let x = 0; x < GRID_WIDTH; x++) {
                if (grid[y][x].isMine) {
                    grid[y][x].isRevealed = true;
                }
            }
        }
        renderGrid();
    }
}

// Start the game when page loads
document.addEventListener('DOMContentLoaded', initGame);
