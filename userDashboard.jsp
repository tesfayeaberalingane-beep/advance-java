<%@ page import="model.User" %>
<%@ page import="dao.BookDAO" %>
<%@ page import="dao.BorrowDAO" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"user".equals(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String section = request.getParameter("section") != null ? request.getParameter("section") : "dashboard";
    String message = request.getParameter("message");
    String error = request.getParameter("error");
    
    BookDAO bookDAO = new BookDAO();
    BorrowDAO borrowDAO = new BorrowDAO();
    
    List<model.Book> books = null;
    List<model.BorrowRecord> history = null;
    
    if ("books".equals(section)) {
        books = bookDAO.getAllBooks();
    } else if ("history".equals(section)) {
        history = borrowDAO.getBorrowHistory(user.getUserId());
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>User Dashboard - Digital Library</title>
    <!-- Link to external CSS file -->
    <link rel="stylesheet" type="text/css" href="css/user-dashboard.css">
    
    <!-- Optional: Add Font Awesome from CDN -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.min.css">
</head>
<body>
    <div class="sidebar">
        <h2>Digital Library</h2>
        <ul>
            <li><a href="?section=dashboard" class="<%= section.equals("dashboard") ? "active" : "" %>">Dashboard</a></li>
            <li><a href="?section=books" class="<%= section.equals("books") ? "active" : "" %>">Browse Books</a></li>
            <li><a href="?section=history" class="<%= section.equals("history") ? "active" : "" %>">My History</a></li>
            <li><a href="bookSearch.jsp">Search Books</a></li>
            <li><a href="UserServlet?action=logout">Logout</a></li>
        </ul>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Welcome, <%= user.getName() %></h1>
            <div class="header-badge">
                <span>User Dashboard</span>
            </div>
        </div>

        <% if (message != null) { %>
            <div class="message success"><%= message %></div>
        <% } %>
        
        <% if (error != null) { %>
            <div class="message error"><%= error %></div>
        <% } %>

        <% if (section.equals("dashboard")) { %>
            <div class="stats">
             <%
    // Use existing methods instead
    List<model.BorrowRecord> activeBorrows = borrowDAO.getBorrowHistory(user.getUserId());
    int borrowedCount = 0;
    for (model.BorrowRecord record : activeBorrows) {
        if ("borrowed".equals(record.getStatus()) || "overdue".equals(record.getStatus())) {
            borrowedCount++;
        }
    }
    
    int historyCount = history != null ? history.size() : 0;
    
    // For available books count, use getAllBooks() and count available
    List<model.Book> allBooks = bookDAO.getAllBooks();
    int availableBooks = 0;
    for (model.Book book : allBooks) {
        if (book.getAvailableCopies() > 0) {
            availableBooks++;
        }
    }
%>
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fa fa-book"></i>
                    </div>
                    <h3>Books Borrowed</h3>
                    <div class="number"><%= borrowedCount %></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fa fa-history"></i>
                    </div>
                    <h3>Total History</h3>
                    <div class="number"><%= historyCount %></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fa fa-book-open"></i>
                    </div>
                    <h3>Available Books</h3>
                    <div class="number"><%= availableBooks %></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fa fa-star"></i>
                    </div>
                    <h3>Account Status</h3>
                    <div class="status-badge active">Active</div>
                </div>
            </>

            <div class="card welcome-card">
                <h2>Welcome to Digital Library</h2>
                <p class="welcome-message">You can browse books, borrow them, and manage your reading history.</p>
                
                <div class="quick-actions">
                    <a href="?section=books" class="btn browse-btn">
                        <i class="fa fa-book"></i> Browse Books
                    </a>
                    <a href="bookSearch.jsp" class="btn search-btn">
                        <i class="fa fa-search"></i> Search Books
                    </a>
                    <a href="?section=history" class="btn history-btn">
                        <i class="fa fa-history"></i> View My History
                    </a>
                </div>
            </div>

        <% } else if (section.equals("books")) { %>
            <div class="card">
                <div class="card-header">
                    <h2>Available Books</h2>
                    <div class="search-box">
                        <a href="bookSearch.jsp" class="btn search-btn">
                            <i class="fa fa-search-plus"></i> Advanced Search
                        </a>
                    </div>
                </div>
                
                <div class="book-grid">
                    <% if (books != null && !books.isEmpty()) {
                        for (model.Book book : books) { %>
                    <div class="book-card">
                        <div class="book-header">
                            <h3 class="book-title"><%= book.getTitle() %></h3>
                            <span class="book-category"><%= book.getCategory() %></span>
                        </div>
                        
                        <div class="book-details">
                            <p class="book-info"><strong>Author:</strong> <%= book.getAuthor() %></p>
                            <p class="book-info"><strong>ISBN:</strong> <span class="book-isbn"><%= book.getIsbn() %></span></p>
                            <p class="book-description">
                                <%= book.getDescription() != null && book.getDescription().length() > 120 ? 
                                    book.getDescription().substring(0, 120) + "..." : 
                                    book.getDescription() != null ? book.getDescription() : "No description available." %>
                            </p>
                        </div>
                        
                        <div class="book-availability">
                            <div class="availability-info">
                                <span class="available-label">Available Copies:</span>
                                <span class="available-count"><%= book.getAvailableCopies() %></span>
                                <span class="total-count">/ <%= book.getTotalCopies() %></span>
                            </div>
                            <div class="availability-bar">
                                <div class="availability-fill" style="width: <%= (book.getAvailableCopies() * 100) / book.getTotalCopies() %>%"></div>
                            </div>
                        </div>

                        <div class="book-actions">
                            <% if (book.getAvailableCopies() > 0) { %>
                                <form action="BorrowServlet" method="post" class="borrow-form">
                                    <input type="hidden" name="action" value="borrow">
                                    <input type="hidden" name="bookId" value="<%= book.getBookId() %>">
                                    <button type="submit" class="btn borrow-btn">
                                        <i class="fa fa-book"></i> Borrow Book
                                    </button>
                                </form>
                            <% } else { %>
                                <div class="out-of-stock">
                                    <i class="fa fa-times-circle"></i> Out of Stock
                                </div>
                            <% } %>
                            
                            <% if (book.getDigitalCopy() != null && !book.getDigitalCopy().isEmpty()) { %>
                                <a href="BookServlet?action=download&file=<%= book.getDigitalCopy() %>" 
                                   class="btn download-btn">
                                    <i class="fa fa-download"></i> Download PDF
                                </a>
                            <% } %>
                        </div>
                    </div>
                    <% } } else { %>
                    <div class="no-books">
                        <div class="no-books-content">
                            <i class="fa fa-book-open no-books-icon"></i>
                            <h3>No Books Available</h3>
                            <p>All books are currently borrowed. Please check back later.</p>
                            <a href="bookSearch.jsp" class="btn search-btn">Search for Books</a>
                        </div>
                    </div>
                    <% } %>
                </div>
            </div>

        <% } else if (section.equals("history")) { %>
            <div class="card">
                <h2>My Borrowing History</h2>
                
                <% if (history != null && !history.isEmpty()) { %>
                <div class="table-container">
                    <table class="history-table">
                        <thead>
                            <tr>
                                <th>Book Title</th>
                                <th>Borrow Date</th>
                                <th>Due Date</th>
                                <th>Return Date</th>
                                <th>Fine</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (model.BorrowRecord record : history) { 
                                boolean canReturn = "borrowed".equals(record.getStatus()) || "overdue".equals(record.getStatus());
                            %>
                            <tr class="history-row">
                                <td class="book-title-cell">
                                    <div class="book-title"><%= record.getBookTitle() %></div>
                                </td>
                                <td><%= record.getBorrowDate() %></td>
                                <td><%= record.getDueDate() %></td>
                                <td><%= record.getReturnDate() != null ? record.getReturnDate() : "<span class='not-returned'>Not Returned</span>" %></td>
                                <td class="fine-cell">$<%= String.format("%.2f", record.getFine()) %></td>
                                <td>
                                    <span class="status-<%= record.getStatus() %>">
                                        <%= record.getStatus() %>
                                    </span>
                                </td>
                                <td class="action-cell">
                                    <% if (canReturn) { %>
                                        <a href="BorrowServlet?action=return&borrowId=<%= record.getBorrowId() %>" 
                                           class="btn return-btn">
                                            <i class="fa fa-undo"></i> Return
                                        </a>
                                    <% } else { %>
                                        <span class="returned-badge">
                                            <i class="fa fa-check-circle"></i> Returned
                                        </span>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div class="no-history">
                    <div class="no-history-content">
                        <i class="fa fa-history no-history-icon"></i>
                        <h3>No Borrowing History</h3>
                        <p>You haven't borrowed any books yet. Start by browsing our collection!</p>
                        <a href="?section=books" class="btn browse-btn">Browse Books</a>
                    </div>
                </div>
                <% } %>
            </div>
        <% } %>
    </div>
</body>
</html>