using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using HelpDesk.Models;

namespace HelpDesk.Views
{

    public partial class MainWindow : Window
    {
        private void SearchButton_Click(object sender, RoutedEventArgs e)
        {
            string searchText =
                SearchTextBox.Text.Trim().ToLower();

            var result = tickets
                .Where(ticket =>
                    ticket.Description
                        .ToLower()
                        .Contains(searchText))
                .ToList();

            TicketsDataGrid.ItemsSource = result;
        }

        private List<Ticket> tickets = new List<Ticket>();
        private void LogoutButton_Click(object sender, RoutedEventArgs e)
        {
            MessageBoxResult result =
                MessageBox.Show(
                    "Выйти из учётной записи?",
                    "HelpDesk",
                    MessageBoxButton.YesNo,
                    MessageBoxImage.Question);

            if (result != MessageBoxResult.Yes)
            {
                return;
            }

            LoginWindow loginWindow =
                new LoginWindow();

            loginWindow.Show();

            Close();
        }
        private void ResetFilterButton_Click(object sender, RoutedEventArgs e)
        {
            SearchTextBox.Clear();

            StatusComboBox.SelectedIndex = 0;

            TicketsDataGrid.ItemsSource = tickets;
        }

        private void AddTicketButton_Click(object sender, RoutedEventArgs e)
        {
            TicketCreateWindow window = new TicketCreateWindow();
            window.Owner = this;
            window.ShowDialog();
        }

        public MainWindow()
        {
            InitializeComponent();

            var testTickets = new List<Ticket>
            {
                new Ticket
                {
                    Id = 1,
                    Category = "Сеть",
                    Description = "Нет доступа в Интернет",
                    Priority = "Высокий",
                    Status = "Новая",
                    CreatedAt = DateTime.Now
                },

                new Ticket
                {
                    Id = 2,
                    Category = "ПО",
                    Description = "Не запускается Microsoft Word",
                    Priority = "Средний",
                    Status = "В работе",
                    CreatedAt = DateTime.Now
                },

                new Ticket
                {
                    Id = 3,
                    Category = "Оборудование",
                    Description = "Не работает принтер",
                    Priority = "Низкий",
                    Status = "Выполнена",
                    CreatedAt = DateTime.Now
                }
            };

            TicketsDataGrid.ItemsSource = testTickets;
        }
    }
}
